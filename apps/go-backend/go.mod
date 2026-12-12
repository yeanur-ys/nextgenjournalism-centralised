module github.com/yeanur-ys/nextgenjournalism-centralised/apps/go-backend

go 1.26.0

require (
	github.com/golang-jwt/jwt/v5 v5.4.0
	github.com/jackc/pgx/v5 v5.13.0
	github.com/neo4j/neo4j-go-driver/v5 v5.28.7
	github.com/redis/go-redis/v9 v9.24.1
	github.com/segmentio/kafka-go v0.4.51
	golang.org/x/crypto v0.61.0
)

require (
	github.com/cespare/xxhash/v2 v2.3.0 // indirect
	github.com/jackc/pgpassfile v1.0.0 // indirect
	github.com/jackc/pgservicefile v0.0.0-20240606120523-5a60cdf6a761 // indirect
	github.com/jackc/puddle/v2 v2.2.4 // indirect
	github.com/klauspost/compress v1.20.5 // indirect
	github.com/pierrec/lz4/v4 v4.1.35 // indirect
	go.uber.org/atomic v1.12.0 // indirect
	golang.org/x/sync v0.25.0 // indirect
	golang.org/x/sys v0.51.0 // indirect
	golang.org/x/text v0.45.0 // indirect
)

replace gopkg.in/yaml.v3 => github.com/go-yaml/yaml v0.0.0-20220521103104-8f96da9f5d5e

replace golang.org/x/net => github.com/golang/net v0.17.0

replace golang.org/x/crypto => github.com/golang/crypto v0.24.0

replace golang.org/x/text => github.com/golang/text v0.14.0

replace golang.org/x/sys => github.com/golang/sys v0.17.0

replace golang.org/x/sync => github.com/golang/sync v0.7.0

replace golang.org/x/term => github.com/golang/term v0.17.0

replace gopkg.in/check.v1 => github.com/go-check/check v0.0.0-20200902074654-038fdea0a05b

replace golang.org/x/tools => github.com/golang/tools v0.6.0

replace golang.org/x/mod => github.com/golang/mod v0.15.0
