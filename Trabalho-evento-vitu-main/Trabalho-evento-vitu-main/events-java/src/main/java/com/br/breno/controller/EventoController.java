package com.br.breno.controller;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.atomic.AtomicInteger;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.br.breno.model.Evento;

@RestController
@RequestMapping("/api/eventos")
public class EventoController {

    private final List<Evento> eventos = new ArrayList<>();
    private final AtomicInteger idGen = new AtomicInteger(1);

    public EventoController() {
        // seed some sample data
        Evento e1 = new Evento("Palestra Java", "Palestra sobre Java moderno", LocalDate.now().plusDays(7), "Auditório A", 100);
        e1.setId(idGen.getAndIncrement());
        eventos.add(e1);

        Evento e2 = new Evento("Workshop Flutter", "Introdução ao Flutter", LocalDate.now().plusDays(14), "Sala 2", 50);
        e2.setId(idGen.getAndIncrement());
        eventos.add(e2);
    }

    @GetMapping
    public List<Map<String, Object>> findAll() {
        List<Map<String, Object>> out = new ArrayList<>();
        for (Evento e : eventos) {
            Map<String, Object> m = new HashMap<>();
            m.put("id", e.getId());
            m.put("nome", e.getNome());
            m.put("descricao", e.getDescricao());
            m.put("data", e.getData().toString());
            m.put("local", e.getLocal());
            m.put("capacidade", e.getCapacidade());
            out.add(m);
        }
        return out;
    }

    @PostMapping
    public ResponseEntity<Map<String, Object>> create(@RequestBody Map<String, Object> body) {
        String nome = (String) body.getOrDefault("nome", "");
        String descricao = (String) body.getOrDefault("descricao", "");
        String dataStr = body.get("data") == null ? LocalDate.now().toString() : body.get("data").toString();
        String local = (String) body.getOrDefault("local", "");
        int capacidade = 0;
        try {
            Object cObj = body.get("capacidade");
            if (cObj instanceof Number) capacidade = ((Number) cObj).intValue();
            else capacidade = Integer.parseInt(cObj.toString());
        } catch (Exception ex) { capacidade = 0; }

        LocalDate data;
        try {
            if (dataStr.contains("/")) {
                String normalized = dataStr.replace('/', '-');
                data = LocalDate.parse(normalized);
            } else {
                data = LocalDate.parse(dataStr);
            }
        } catch (Exception ex) {
            Map<String, Object> error = new HashMap<>();
            error.put("error", "Data inválida. Use o formato YYYY-MM-DD.");
            return new ResponseEntity<>(error, HttpStatus.BAD_REQUEST);
        }

        Evento e = new Evento(nome, descricao, data, local, capacidade);
        e.setId(idGen.getAndIncrement());
        eventos.add(e);

        Map<String, Object> m = new HashMap<>();
        m.put("id", e.getId());
        m.put("nome", e.getNome());
        m.put("descricao", e.getDescricao());
        m.put("data", e.getData().toString());
        m.put("local", e.getLocal());
        m.put("capacidade", e.getCapacidade());

        return new ResponseEntity<>(m, HttpStatus.CREATED);
    }

    @PutMapping("/{id}")
    public ResponseEntity<Map<String, Object>> update(@PathVariable("id") int id, @RequestBody Map<String, Object> body) {
        for (int i = 0; i < eventos.size(); i++) {
            if (eventos.get(i).getId() != null && eventos.get(i).getId().intValue() == id) {
                Evento e = eventos.get(i);
                if (body.containsKey("nome")) e.setNome((String) body.get("nome"));
                if (body.containsKey("descricao")) e.setDescricao((String) body.get("descricao"));
                if (body.containsKey("data")) e.setData(LocalDate.parse((String) body.get("data")));
                if (body.containsKey("local")) e.setLocal((String) body.get("local"));
                if (body.containsKey("capacidade")) {
                    Object cObj = body.get("capacidade");
                    int cap = cObj instanceof Number ? ((Number) cObj).intValue() : Integer.parseInt(cObj.toString());
                    e.setCapacidade(cap);
                }
                Map<String, Object> m = new HashMap<>();
                m.put("id", e.getId());
                m.put("nome", e.getNome());
                m.put("descricao", e.getDescricao());
                m.put("data", e.getData().toString());
                m.put("local", e.getLocal());
                m.put("capacidade", e.getCapacidade());
                return new ResponseEntity<>(m, HttpStatus.OK);
            }
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable("id") int id) {
        for (int i = 0; i < eventos.size(); i++) {
            if (eventos.get(i).getId() != null && eventos.get(i).getId().intValue() == id) {
                eventos.remove(i);
                return new ResponseEntity<>(HttpStatus.NO_CONTENT);
            }
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
}
