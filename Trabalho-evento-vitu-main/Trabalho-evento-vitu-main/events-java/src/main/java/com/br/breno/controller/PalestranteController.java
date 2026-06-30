package com.br.breno.controller;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.atomic.AtomicInteger;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.br.breno.model.Palestrante;

@RestController
@RequestMapping("/api/palestrantes")
public class PalestranteController {

    private final List<Palestrante> palestrantes = new ArrayList<>();
    private final AtomicInteger idGen = new AtomicInteger(1);

    public PalestranteController() {
        Palestrante p1 = new Palestrante("Ana Silva", "Currículo da Ana", "Java");
        p1.setId(idGen.getAndIncrement());
        palestrantes.add(p1);

        Palestrante p2 = new Palestrante("Carlos Mendes", "Currículo do Carlos", "Flutter");
        p2.setId(idGen.getAndIncrement());
        palestrantes.add(p2);
    }

    @GetMapping
    public List<Map<String,Object>> findAll() {
        List<Map<String,Object>> out = new ArrayList<>();
        for (Palestrante p : palestrantes) {
            Map<String,Object> m = new HashMap<>();
            m.put("id", p.getId());
            m.put("nome", p.getNome());
            m.put("curriculo", p.getCurriculo());
            m.put("areaAtuacao", p.getAreaAtuacao());
            out.add(m);
        }
        return out;
    }

    @PostMapping
    public ResponseEntity<Map<String,Object>> create(@RequestBody Map<String,Object> body) {
        String nome = (String) body.getOrDefault("nome","" );
        String curriculo = (String) body.getOrDefault("curriculo","" );
        String area = (String) body.getOrDefault("areaAtuacao","" );
        Palestrante p = new Palestrante(nome, curriculo, area);
        p.setId(idGen.getAndIncrement());
        palestrantes.add(p);
        Map<String,Object> m = new HashMap<>();
        m.put("id", p.getId());
        m.put("nome", p.getNome());
        m.put("curriculo", p.getCurriculo());
        m.put("areaAtuacao", p.getAreaAtuacao());
        return new ResponseEntity<>(m, HttpStatus.CREATED);
    }

    @PutMapping("/{id}")
    public ResponseEntity<Map<String,Object>> update(@PathVariable("id") int id, @RequestBody Map<String,Object> body) {
        for (int i = 0; i < palestrantes.size(); i++) {
            if (palestrantes.get(i).getId() != null && palestrantes.get(i).getId().intValue() == id) {
                Palestrante p = palestrantes.get(i);
                if (body.containsKey("nome")) p.setNome((String) body.get("nome"));
                if (body.containsKey("curriculo")) p.setCurriculo((String) body.get("curriculo"));
                if (body.containsKey("areaAtuacao")) p.setAreaAtuacao((String) body.get("areaAtuacao"));
                Map<String,Object> m = new HashMap<>();
                m.put("id", p.getId());
                m.put("nome", p.getNome());
                m.put("curriculo", p.getCurriculo());
                m.put("areaAtuacao", p.getAreaAtuacao());
                return new ResponseEntity<>(m, HttpStatus.OK);
            }
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable("id") int id) {
        for (int i = 0; i < palestrantes.size(); i++) {
            if (palestrantes.get(i).getId() != null && palestrantes.get(i).getId().intValue() == id) {
                palestrantes.remove(i);
                return new ResponseEntity<>(HttpStatus.NO_CONTENT);
            }
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }
}
