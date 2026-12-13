package io.renren.modules.oss.cloud;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

@EnabledIfEnvironmentVariable(named = "RENREN_COS_SMOKE_TEST", matches = "true")
class QcloudCosSmokeTest {

    @Test
    void uploadAndReadPublicObject() throws Exception {
        CloudStorageConfig config = new CloudStorageConfig();
        config.setType(3);
        config.setQcloudDomain("https://cenweijin-1303826632.cos.ap-guangzhou.myqcloud.com");
        config.setQcloudPrefix("note/_smoke");
        config.setQcloudAppId(1303826632);
        config.setQcloudSecretId(requiredEnv("RENREN_QCLOUD_SECRET_ID"));
        config.setQcloudSecretKey(requiredEnv("RENREN_QCLOUD_SECRET_KEY"));
        config.setQcloudBucketName("cenweijin-1303826632");
        config.setQcloudRegion("ap-guangzhou");

        QcloudCloudStorageService service = new QcloudCloudStorageService(config);
        String url = service.uploadSuffix(
                "renren COS smoke test".getBytes(StandardCharsets.UTF_8),
                "txt"
        );
        assertNotNull(url);
        assertTrue(url.startsWith(config.getQcloudDomain() + "/"));
        System.out.println("COS_SMOKE_URL=" + url);

        HttpRequest request = HttpRequest.newBuilder(URI.create(url))
                .timeout(Duration.ofSeconds(20))
                .GET()
                .build();
        HttpResponse<String> response = HttpClient.newHttpClient()
                .send(request, HttpResponse.BodyHandlers.ofString());

        assertEquals(200, response.statusCode());
    }

    private static String requiredEnv(String name) {
        String value = System.getenv(name);
        assertNotNull(value, name + " is required");
        assertTrue(!value.isBlank(), name + " must not be blank");
        return value;
    }
}
