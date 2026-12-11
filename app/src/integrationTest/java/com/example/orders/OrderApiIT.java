package com.example.orders;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.client.RestTestClient;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class OrderApiIT {

  @LocalServerPort int port;

  RestTestClient client;

  @BeforeEach
  void setUp() {
    client = RestTestClient.bindToServer().baseUrl("http://localhost:" + port).build();
  }

  @Test
  void createsAndReadsAnOrder() {
    Order created =
        client
            .post()
            .uri("/api/orders")
            .contentType(MediaType.APPLICATION_JSON)
            .body(new OrderRequest("keyboard", 2))
            .exchange()
            .expectStatus()
            .isCreated()
            .expectBody(Order.class)
            .returnResult()
            .getResponseBody();

    client
        .get()
        .uri("/api/orders/{id}", created.id())
        .exchange()
        .expectStatus()
        .isOk()
        .expectBody()
        .jsonPath("$.item")
        .isEqualTo("keyboard");

    client.get().uri("/api/orders").exchange().expectStatus().isOk();
  }

  @Test
  void rejectsAnInvalidOrder() {
    client
        .post()
        .uri("/api/orders")
        .contentType(MediaType.APPLICATION_JSON)
        .body(new OrderRequest("", 0))
        .exchange()
        .expectStatus()
        .isBadRequest();
  }

  @Test
  void returnsNotFoundForUnknownOrder() {
    client.get().uri("/api/orders/999").exchange().expectStatus().isNotFound();
  }

  @Test
  void exposesReadinessProbe() {
    client.get().uri("/actuator/health/readiness").exchange().expectStatus().isOk();
  }
}
