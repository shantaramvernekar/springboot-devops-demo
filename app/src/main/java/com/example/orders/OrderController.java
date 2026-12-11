package com.example.orders;

import jakarta.validation.Valid;
import java.net.URI;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/orders")
public class OrderController {

  private final OrderService service;

  public OrderController(OrderService service) {
    this.service = service;
  }

  @GetMapping
  public List<Order> list() {
    return service.findAll();
  }

  @GetMapping("/{id}")
  public ResponseEntity<Order> get(@PathVariable long id) {
    return ResponseEntity.of(service.find(id));
  }

  @PostMapping
  public ResponseEntity<Order> create(@Valid @RequestBody OrderRequest request) {
    Order order = service.create(request);
    return ResponseEntity.created(URI.create("/api/orders/" + order.id())).body(order);
  }
}
