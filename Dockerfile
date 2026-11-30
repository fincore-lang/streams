# Ultra-minimal FROM scratch image (~180 KB total!)
# Build the static FinCore binary first: `make build`
FROM scratch
COPY bin/finc-streams /finc-streams
VOLUME ["/data"]
EXPOSE 8080
ENTRYPOINT ["/finc-streams"]
CMD ["--serve=0.0.0.0:8080", "--wal=/data/streams.wal"]
