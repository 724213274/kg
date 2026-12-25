package io.renren.modules.oss.service;

import io.renren.common.exception.ErrorCode;
import io.renren.common.exception.RenException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.concurrent.TimeUnit;

/**
 * Converts uploaded MP4 files to codecs that desktop and mobile browsers can
 * decode consistently. Phone recordings are commonly HEVC/H.265, while Chrome
 * and Firefox usually only support H.264 in MP4 containers.
 */
@Service
public class VideoCompatibilityService {
    private static final Pattern DURATION_PATTERN =
            Pattern.compile("Duration:\\s*(\\d+):(\\d+):(\\d+(?:\\.\\d+)?)");

    @Value("${renren.oss.ffmpeg-path:ffmpeg}")
    private String ffmpegPath;

    public byte[] ensureBrowserCompatible(byte[] data, String suffix) {
        if (!"mp4".equalsIgnoreCase(suffix)) {
            return data;
        }

        Path input = null;
        Path output = null;
        try {
            input = Files.createTempFile("renren-video-", ".mp4");
            output = Files.createTempFile("renren-video-h264-", ".mp4");
            Files.write(input, data);

            Process process = new ProcessBuilder(
                    ffmpegPath,
                    "-y",
                    "-i", input.toString(),
                    "-c:v", "libx264",
                    "-preset", "veryfast",
                    "-crf", "23",
                    "-pix_fmt", "yuv420p",
                    "-c:a", "aac",
                    "-b:a", "128k",
                    "-movflags", "+faststart",
                    output.toString()
            ).redirectErrorStream(true).start();

            String processOutput = new String(process.getInputStream().readAllBytes(), StandardCharsets.UTF_8);
            boolean finished = process.waitFor(5, TimeUnit.MINUTES);
            if (!finished) {
                process.destroyForcibly();
                throw new IllegalStateException("视频转码超时");
            }
            if (process.exitValue() != 0 || Files.size(output) == 0) {
                throw new IllegalStateException("FFmpeg 转码失败：" + tail(processOutput));
            }
            return Files.readAllBytes(output);
        } catch (IOException | InterruptedException | IllegalStateException e) {
            if (e instanceof InterruptedException) {
                Thread.currentThread().interrupt();
            }
            throw new RenException(ErrorCode.OSS_UPLOAD_FILE_ERROR, e, "视频转换失败");
        } finally {
            deleteQuietly(input);
            deleteQuietly(output);
        }
    }

    /**
     * Reads duration from FFmpeg output and extracts a first-frame poster.
     * Metadata failure never blocks upload; callers receive null fields.
     */
    public VideoMetadata extractMetadata(byte[] videoData) {
        Path input = null;
        try {
            input = Files.createTempFile("renren-video-meta-", ".mp4");
            Files.write(input, videoData);
            Double duration = parseDuration(probe(input));
            byte[] posterBytes = extractPoster(input);
            return new VideoMetadata(duration, posterBytes);
        } catch (Exception e) {
            if (e instanceof InterruptedException) {
                Thread.currentThread().interrupt();
            }
            return new VideoMetadata(null, null);
        } finally {
            deleteQuietly(input);
        }
    }

    private String probe(Path input) throws IOException, InterruptedException {
        Process process = new ProcessBuilder(
                ffmpegPath, "-hide_banner", "-i", input.toString()
        ).redirectErrorStream(true).start();
        String output = new String(process.getInputStream().readAllBytes(), StandardCharsets.UTF_8);
        process.waitFor(20, TimeUnit.SECONDS);
        return output;
    }

    private byte[] extractPoster(Path input) {
        Path output = null;
        try {
            output = Files.createTempFile("renren-video-poster-", ".jpg");
            if (renderPoster(input, output, "0.3") || renderPoster(input, output, "0")) {
                if (Files.exists(output) && Files.size(output) > 0) {
                    return Files.readAllBytes(output);
                }
            }
        } catch (Exception e) {
            if (e instanceof InterruptedException) {
                Thread.currentThread().interrupt();
            }
        } finally {
            deleteQuietly(output);
        }
        return null;
    }

    private boolean renderPoster(Path input, Path output, String seekSeconds) {
        try {
            Files.deleteIfExists(output);
            Process process = new ProcessBuilder(
                    ffmpegPath,
                    "-y",
                    "-ss", seekSeconds,
                    "-i", input.toString(),
                    "-frames:v", "1",
                    "-vf", "scale=720:-2",
                    "-q:v", "4",
                    output.toString()
            ).redirectErrorStream(true).start();
            process.getInputStream().readAllBytes();
            boolean finished = process.waitFor(30, TimeUnit.SECONDS);
            if (!finished) {
                process.destroyForcibly();
                return false;
            }
            return process.exitValue() == 0 && Files.exists(output) && Files.size(output) > 0;
        } catch (Exception e) {
            if (e instanceof InterruptedException) {
                Thread.currentThread().interrupt();
            }
            return false;
        }
    }

    private Double parseDuration(String output) {
        if (output == null) {
            return null;
        }
        Matcher matcher = DURATION_PATTERN.matcher(output);
        if (!matcher.find()) {
            return null;
        }
        try {
            int hours = Integer.parseInt(matcher.group(1));
            int minutes = Integer.parseInt(matcher.group(2));
            double seconds = Double.parseDouble(matcher.group(3));
            return hours * 3600.0 + minutes * 60.0 + seconds;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    public static class VideoMetadata {
        private final Double duration;
        private final byte[] posterBytes;

        public VideoMetadata(Double duration, byte[] posterBytes) {
            this.duration = duration;
            this.posterBytes = posterBytes;
        }

        public Double getDuration() {
            return duration;
        }

        public byte[] getPosterBytes() {
            return posterBytes;
        }
    }

    private String tail(String value) {
        String text = value == null ? "" : value.trim();
        return text.length() <= 800 ? text : text.substring(text.length() - 800);
    }

    private void deleteQuietly(Path path) {
        if (path == null) {
            return;
        }
        try {
            Files.deleteIfExists(path);
        } catch (IOException ignored) {
            // Temporary files do not affect the upload result.
        }
    }
}
