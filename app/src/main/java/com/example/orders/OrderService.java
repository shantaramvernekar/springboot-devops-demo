package com.example.orders;

import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;
import org.springframework.stereotype.Service;

/** In-memory store, so the demo needs no database. */
@Service
public class OrderService {

  private final Map<Long, Order> orders = new ConcurrentHashMap<>();
  private final AtomicLong ids = new AtomicLong();

  public Order create(OrderRequest request) {
    Order order = new Order(ids.incrementAndGet(), request.item(), request.quantity());
    orders.put(order.id(), order);
    return order;
  }

  public Optional<Order> find(long id) {
    return Optional.ofNullable(orders.get(id));
  }

  public List<Order> findAll() {
    return orders.values().stream().sorted(Comparator.comparingLong(Order::id)).toList();
  }
}
