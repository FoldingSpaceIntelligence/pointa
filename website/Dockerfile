ARG NGINX_IMAGE=swr.cn-north-4.myhuaweicloud.com/ddn-k8s/docker.io/library/nginx:1.27-alpine
FROM ${NGINX_IMAGE}

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY index.html press.html brand.html styles.css brand.css app.js particles.js privacy.html privacy-en.html privacy.css /usr/share/nginx/html/
COPY assets/ /usr/share/nginx/html/assets/
COPY prototype/ /usr/share/nginx/html/prototype/
RUN chmod -R a+rX /usr/share/nginx/html

EXPOSE 80
