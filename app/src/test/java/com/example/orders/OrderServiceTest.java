package com.example.orders;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class OrderServiceTest {

  private final OrderService service = new OrderService();

  @Test
  void createsOrdersWithIncreasingIds() {
    Order first = service.create(new OrderRequest("book", 1));
    Order second = service.create(new OrderRequest("pen", 3));

    assertThat(service.findAll()).containsExactly(first, second);
    assertThat(second.id()).isGreaterThan(first.id());
  }

  @Test
  void returnsEmptyForUnknownId() {
    assertThat(service.find(99)).isEmpty();
  }
}
