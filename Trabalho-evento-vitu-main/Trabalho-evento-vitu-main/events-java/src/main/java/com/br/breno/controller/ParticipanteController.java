package com.br.breno.controller;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.atomic.AtomicInteger;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.br.breno.model.Participante;

@RestController
@RequestMapping("/api/participantes")
public class ParticipanteController {

    private final List<Participante> participantes = new ArrayList<>();
    private final AtomicInteger idGen = new AtomicInteger(1);

    public ParticipanteController() {
        Participante p1 = new Participante("João Souza", "joao@example.com", "12345678901");
        p1.setId(idGen.getAndIncrement());
        participantes.add(p1);

        Participante p2 = new Participante("Maria Lima", "maria@example.com", "10987654321");
        p2.setId(idGen.getAndIncrement());
        participantes.add(p2);
    }

    @GetMapping
    public List<Map<String,Object>> findAll() {
        List<Map<String,Object>> out = new ArrayList<>();
        for (Participante p : participantes) {
            Map<String,Object> m = new HashMap<>();
            m.put("id", p.getId());
            m.put("nome", p.getNome());
            m.put("email", p.getEmail());
            m.put("cpf", p.getCpf());
            out.add(m);
        }
        return out;
    }

    @PostMapping
    public ResponseEntity<Map<String,Object>> create(@RequestBody Map<String,Object> body) {
        String nome = (String) body.getOrDefault("nome","" );
        String email = (String) body.getOrDefault("email","" );
        String cpf = (String) body.getOrDefault("cpf","" );
        Participante p = new Participante(nome, email, cpf);
        p.setId(idGen.getAndIncrement());
        participantes.add(p);
        Map<String,Object> m = new HashMap<>();
        m.put("id", p.getId());
        m.put("nome", p.getNome());
        m.put("email", p.getEmail());
        m.put("cpf", p.getCpf());
        return new ResponseEntity<>(m, HttpStatus.CREATED);
    }

    @PutMapping("/{id}")
    public ResponseEntity<Map<String,Object>> update(@PathVariable("id") int id, @RequestBody Map<String,Object> body) {
        for (int i = 0; i < participantes.size(); i++) {
            if (participantes.get(i).getId() != null && participantes.get(i).getId().intValue() == id) {
                Participante p = participantes.get(i);
                if (body.containsKey("nome")) p.setNome((String) body.get("nome"));
                if (body.containsKey("email")) p.setEmail((String) body.get("email"));
                if (body.containsKey("cpf")) p.setCpf((String) body.get("cpf"));
                Map<String,Object> m = new HashMap<>();
                m.put("id", p.getId());
                m.put("nome", p.getNome());
                m.put("email", p.getEmail());
                m.put("cpf", p.getCpf());
                return new ResponseEntity<>(m, HttpStatus.OK);
            }
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable("id") int id) {
        for (int i = 0; i < participantes.size(); i++) {
            if (participantes.get(i).getId() != null && participantes.get(i).getId().intValue() == id) {
                participantes.remove(i);
                return new ResponseEntity<>(HttpStatus.NO_CONTENT);
            }
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
}
