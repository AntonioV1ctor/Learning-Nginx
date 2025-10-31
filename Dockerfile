FROM nginx:latest 
COPY nginx.conf /etc/nginx/nginx.conf
COPY mime.types /etc/nginx/
COPY http.d/ /etc/nginx/ 

