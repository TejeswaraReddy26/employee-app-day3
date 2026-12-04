FROM nginx:alpine

LABEL maintainer="DevOps-Team"

WORKDIR /usr/share/nginx/html

COPY src/ /usr/share/nginx/html/

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
