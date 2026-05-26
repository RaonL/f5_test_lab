# f5_test_lab

Containerlab 기반으로 NGINX Load Balancer, Arista cEOS 연동, NGINX API Gateway를 실습하는 네트워크 랩입니다.

이 저장소는 데모 수준의 설정을 넘어, 반복 실행과 검증이 가능하도록 다음 기준을 적용합니다.

- 컨테이너 이미지는 `latest`가 아닌 고정 태그를 사용합니다.
- NGINX 설정은 `nginx -t`로 검증할 수 있습니다.
- cEOS 랩은 startup config를 포함해 배포 직후 라우팅/스위칭이 동작하도록 구성합니다.
- 각 랩은 smoke test 스크립트로 기본 동작을 확인합니다.
- GitHub Actions에서 설정 검증을 수행합니다.

## 요구 사항

- Linux 호스트 또는 WSL2
- Docker
- Containerlab
- cEOS 랩 실행 시 로컬 Docker에 `ceos:4.35.3F` 이미지가 준비되어 있어야 합니다.

## 랩 구성

| 디렉터리 | 목적 | 진입점 |
| --- | --- | --- |
| `nginx_lb/` | Linux router + Linux bridge + NGINX LB | `nginx_lb/nginx-lab.yml` |
| `ceos_lb/` | Arista cEOS L3/L2 + NGINX LB | `ceos_lb/ceos-lb-lab.yml` |
| `nginx_apigw/` | NGINX API Gateway + mock API services | `nginx_apigw/apigw-lab.yml` |

## 빠른 시작

```sh
make validate
```

### Linux + NGINX LB

```sh
make deploy-nginx-lb
make smoke-nginx-lb
make destroy-nginx-lb
```

테스트는 `clab-nginx-lb-router`에서 `http://10.10.10.2`로 요청을 보내고, `web1`/`web2` 응답이 모두 나오는지 확인합니다.

### cEOS + NGINX LB

```sh
make deploy-ceos-lb
make smoke-ceos-lb
make destroy-ceos-lb
```

`ceos_lb/l3router.cfg`는 L3 라우터 인터페이스를 설정하고, `ceos_lb/l2switch.cfg`는 backend VLAN을 구성합니다.

### NGINX API Gateway

```sh
make deploy-apigw
make smoke-apigw
make destroy-apigw
```

호스트에서 바로 확인할 수도 있습니다.

```sh
curl http://127.0.0.1:8080/health
curl http://127.0.0.1:8080/api/v1/users
curl http://127.0.0.1:8080/api/v1/users/1.html
curl http://127.0.0.1:8080/api/v1/products
curl http://127.0.0.1:8080/api/v1/orders
```

## 운영 관점 메모

- 이 랩은 실습용이므로 TLS, 인증, 중앙 로그 수집, 실제 active health check는 포함하지 않습니다.
- OSS NGINX의 upstream health check는 passive 방식입니다. `max_fails`와 `fail_timeout`으로 실패 backend를 일시 제외합니다.
- API Gateway는 `/api/v1/users`, `/api/v1/products`, `/api/v1/orders` prefix를 backend root로 rewrite합니다.
- `nginx:1.27-alpine`과 `alpine:3.21`은 재현성을 위해 고정했습니다. 조직 표준 이미지가 있다면 해당 태그로 교체하세요.
- cEOS 이미지는 라이선스와 배포 정책상 저장소에서 제공하지 않습니다. 로컬 Docker image 이름이 다르면 `ceos_lb/ceos-lb-lab.yml`의 image 값을 수정하세요.

## 검증

로컬 검증:

```sh
sh ./scripts/validate.sh
```

PowerShell 환경:

```powershell
.\scripts\validate.ps1
```

검증 항목:

- 필수 파일 존재 여부
- `latest` 이미지 태그 사용 금지
- Docker가 있을 때 NGINX 설정 문법 검사

GitHub Actions는 push와 pull request에서 같은 검증을 실행합니다.
