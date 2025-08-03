FROM nginx:alpine

COPY index.html /usr/share/nginx/html/index.html

EXPOSE 80

# Railway expects PORT env variable
ENV PORT=80

CMD ["nginx", "-g", "daemon off;"]