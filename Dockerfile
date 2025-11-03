FROM nginx:stable-alpine

WORKDIR /etc/nginx

COPY nginx.conf /etc/nginx/nginx.conf

COPY mime.types /etc/nginx/mime.types

COPY http.d/ /etc/nginx/http.d/

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
