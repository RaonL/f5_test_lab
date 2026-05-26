.PHONY: validate deploy-nginx-lb deploy-ceos-lb deploy-apigw destroy-nginx-lb destroy-ceos-lb destroy-apigw smoke-nginx-lb smoke-ceos-lb smoke-apigw

validate:
	sh ./scripts/validate.sh

deploy-nginx-lb:
	containerlab deploy -t nginx_lb/nginx-lab.yml

deploy-ceos-lb:
	containerlab deploy -t ceos_lb/ceos-lb-lab.yml

deploy-apigw:
	containerlab deploy -t nginx_apigw/apigw-lab.yml

destroy-nginx-lb:
	containerlab destroy -t nginx_lb/nginx-lab.yml --cleanup

destroy-ceos-lb:
	containerlab destroy -t ceos_lb/ceos-lb-lab.yml --cleanup

destroy-apigw:
	containerlab destroy -t nginx_apigw/apigw-lab.yml --cleanup

smoke-nginx-lb:
	sh ./scripts/smoke-nginx-lb.sh

smoke-ceos-lb:
	sh ./scripts/smoke-ceos-lb.sh

smoke-apigw:
	sh ./scripts/smoke-apigw.sh
