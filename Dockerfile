FROM nginx:alpine

# Copy HTML file
COPY index.html /usr/share/nginx/html/index.html

# Copy CSS file
COPY styles.css /usr/share/nginx/html/styles.css

# Copy JavaScript file
COPY script.js /usr/share/nginx/html/script.js

# Expose port 80
EXPOSE 80

# Start nginx
CMD ["nginx", "-g", "daemon off;"]
