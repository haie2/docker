# pull the Node.js Docker image
FROM node:alpine

# create the directory inside the container
WORKDIR /var/www

RUN apk --update add git
RUN npm install pm2 -g


# our app is running on port 3339 within the container, so need to expose it

EXPOSE 3339

