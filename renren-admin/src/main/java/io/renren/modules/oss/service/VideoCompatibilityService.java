package io.renren.modules.oss.service;

import io.renren.common.exception.ErrorCode;
import io.renren.common.exception.RenException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.concurrent.TimeUnit;

/**
 * Converts uploaded MP4 files to codecs that desktop and mobile browsers can
 * decode consistently. Phone recordings are commonly HEVC/H.265, while Chrome
 * and Firefox usually only support H.264 in MP4 containers.
 */
@Service
public class VideoCompatibilityService {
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
