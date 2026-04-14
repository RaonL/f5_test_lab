# f5_test_lab 분석

## 전체 구성 요약
이 저장소는 **Containerlab 기반 네트워크 실습 예제 3개**로 구성되어 있습니다.

1. `nginx_lb/`: 리눅스 라우터 + L2 브리지 + NGINX L4/L7 로드밸런서
2. `ceos_lb/`: Arista cEOS(L3/L2) + NGINX 로드밸런서
3. `nginx_apigw/`: NGINX API Gateway 기반 마이크로서비스 라우팅

핵심 목적은 다음과 같습니다.
- 정적 라우팅/포워딩 실습
- NGINX 업스트림 기반 부하분산 검증
- API Gateway의 경로 기반 라우팅, 간단한 rate limit, 헬스체크 구현

## 시나리오별 분석

### 1) nginx_lb 시나리오
- 토폴로지는 `router(10.10.10.1/24, 10.10.20.1/24)`가 클라이언트망과 서버망을 라우팅합니다.
- `switch` 컨테이너는 Linux bridge(`br0`)를 구성해 web1/web2를 L2로 수용합니다.
- `nginx`는 10.10.10.2/24에서 수신하고, `upstream backend`로 `10.10.20.2`, `10.10.20.3`에 프록시합니다.
- 따라서 `router -> nginx -> web1/web2` 경로로 라운드로빈이 동작합니다.

### 2) ceos_lb 시나리오
- L3/L2 영역을 Arista cEOS로 치환한 형태입니다.
- `client(10.10.10.10/24)`는 `l3router`를 거쳐 NGINX(10.10.20.2)로 접근합니다.
- NGINX는 서버망(10.10.30.0/24)으로 연결되어 web1/web2에 프록시합니다.
- 실습 의도는 벤더 장비(cEOS)와 Linux 기반 서비스(NGINX)의 연동 확인입니다.

### 3) nginx_apigw 시나리오
- `apigw`가 외부 포트 `8080`으로 노출되며 내부적으로 user/product/order API를 경로별로 라우팅합니다.
- `/api/v1/users`, `/api/v1/products`, `/api/v1/orders`에 대해 각각 별도 upstream을 사용합니다.
- `limit_req_zone`/`limit_req`로 IP당 초당 10req 제한(버스트 20)을 설정했습니다.
- `/health` 엔드포인트와 기본 404 JSON 응답이 있어 API Gateway 기본 형태를 갖춥니다.

## 장점
- 실습 목적이 명확하고 파일 수가 적어 학습 진입 장벽이 낮습니다.
- LB 시나리오를 Linux-only와 cEOS 버전으로 각각 제공해 비교 학습이 가능합니다.
- API Gateway 예제에 최소한의 운영 요소(rate-limit, health endpoint)가 포함되어 있습니다.

## 리스크 및 개선 포인트

### 공통
1. **`latest` 이미지 태그 사용**
   - `alpine:latest`, `nginx:latest`는 재현성 저하 요인입니다.
   - 고정 버전 태그 사용을 권장합니다.

2. **초기화 명령의 비결정성**
   - 컨테이너 기동 시 `apt-get update`/`apk add`를 수행하므로 네트워크/미러 상태에 민감합니다.
   - 사전 빌드 이미지(필수 패키지 포함)로 대체하면 안정성이 올라갑니다.

3. **헬스체크 기반 업스트림 관리 부재**
   - `nginx-lb.conf`의 upstream 서버 상태 감지가 제한적입니다.
   - 장애 실습이 목적이라면 passive failover 동작을 문서화하거나 active health check 지원 구성을 고려해야 합니다.

### nginx_apigw 전용
1. **URI 리라이트 동작 주의**
   - `proxy_pass http://user_service/;` 형태는 prefix location과 결합 시 원 요청 경로가 루트로 치환될 수 있습니다.
   - 의도한 백엔드 URI 정책(원본 경로 유지/제거)을 명시적으로 문서화하는 것이 좋습니다.

2. **JSON 응답 헤더**
   - `return` 기반 JSON 응답은 현재 `Content-Type` 헤더를 별도로 추가하고 있습니다.
   - 캐시/보안 헤더까지 확장하면 게이트웨이 샘플 완성도가 높아집니다.

## 권장 검증 절차 (예시)

### nginx_lb
- `containerlab deploy -t nginx_lb/nginx-lab.yml`
- 클라이언트 구간에서 NGINX IP로 반복 요청 후 web1/web2 응답 분산 확인

### ceos_lb
- `containerlab deploy -t ceos_lb/ceos-lb-lab.yml`
- cEOS 인터페이스 상태/라우팅 확인 후 client에서 NGINX 경유 응답 검증

### nginx_apigw
- `containerlab deploy -t nginx_apigw/apigw-lab.yml`
- `curl localhost:8080/api/v1/users` 등 경로별 응답 검증
- 짧은 부하 테스트로 rate limit(10r/s, burst 20) 동작 확인

## 결론
저장소는 네트워크 + NGINX 실습용으로 구조가 간결하고 학습 목적에 적합합니다. 운영 수준의 재현성과 안정성을 높이려면 **이미지/패키지 버전 고정**, **초기화 절차 표준화**, **라우팅/리라이트 정책 문서화**를 우선 적용하는 것이 좋습니다.
