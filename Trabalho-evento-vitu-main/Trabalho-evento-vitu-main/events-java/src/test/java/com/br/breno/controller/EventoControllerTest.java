package com.br.breno.controller;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.HashMap;
import java.util.Map;

import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;

class EventoControllerTest {

    @Test
    void createShouldRejectInvalidDate() {
        EventoController controller = new EventoController();
        Map<String, Object> body = new HashMap<>();
        body.put("nome", "Evento teste");
        body.put("descricao", "Descrição");
        body.put("data", "");
        body.put("local", "Sala");
        body.put("capacidade", 10);

        ResponseEntity<Map<String, Object>> response = controller.create(body);

        assertEquals(HttpStatus.BAD_REQUEST, response.getStatusCode());
        assertTrue(response.getBody().containsKey("error"));
    }

    @Test
    void createShouldAcceptSlashSeparatedDate() {
        EventoController controller = new EventoController();
        Map<String, Object> body = new HashMap<>();
        body.put("nome", "Evento teste");
        body.put("descricao", "Descrição");
        body.put("data", "2026/07/03");
        body.put("local", "Sala");
        body.put("capacidade", 10);

        ResponseEntity<Map<String, Object>> response = controller.create(body);

        assertEquals(HttpStatus.CREATED, response.getStatusCode());
        assertEquals("2026-07-03", response.getBody().get("data"));
    }
}
