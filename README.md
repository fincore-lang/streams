# finc-streams

A **zero-GC, compile-time-verified Incremental Streaming Datalog (DBSP)** engine with **power-loss-safe `O_APPEND` + `fdatasync(2)` WAL** crash recovery — written 100% in **FinCore**.

Think **Feldera / Materialize / Kafka Streams** compiled into a **~160 KB standalone static binary** with an **exact static RAM bound (`finc mem`)**.

## Declarative Streaming Datalog Rules (`topology/fraud.fc` — `package topology pure`)

```prolog
transfer(From, To)  <- SlidingWindow(window = 5m)   % emits +1 on arrival, -1 on expiration!
tainted(X)          :- sanctioned(X)
tainted(Y)          :- tainted(X), transfer(X, Y)   % live incremental recursive graph!
alert(Acc)          :- tainted(Acc), !whitelisted(Acc)
volume(Acc)         =  incremental Z-Set sum of incoming transfer amounts
```

## Compile-Time Capability Isolation (`E5004`)

| Package | Ceiling | Compiler Guarantee |
| :--- | :--- | :--- |
| `topology/` | `package topology pure` | 100% Layer-2 Total, zero I/O, zero `Net`, zero `FS`, zero `Div`, zero `Unsafe` |
| `wal/` | `package wal with FS, Syscall, Unsafe` | Power-loss-safe `O_APPEND` + `fdatasync(2)` WAL + torn-write recovery (zero `Net`, zero `Div`) |
| `server/` | `package server with Net, Stdio, Syscall, Div, Unsafe` | Zero-GC HTTP/1.1 API (`POST /events`, `GET /views`, `GET /health`) |

## Build, Test & Benchmark

```sh
finc build -o bin/finc-streams .
./bin/finc-streams --test     # O_APPEND+fdatasync WAL -> torn-tail crash -> replay -> -1 window retraction
./bin/finc-streams --bench    # 50,000 incremental DBSP events throughput benchmark
finc test ./topology
finc check --json .
finc mem .

# Run live HTTP server:
./bin/finc-streams --serve=127.0.0.1:8080 --wal=/tmp/streams.wal
curl -X POST http://127.0.0.1:8080/events -d '{"kind":"sanction","account":10}'
curl -X POST http://127.0.0.1:8080/events -d '{"kind":"transfer","ts_ms":1000,"from":10,"to":20,"amount":500}'
curl http://127.0.0.1:8080/views
```
