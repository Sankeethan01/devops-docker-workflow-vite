# set the base image to create the image for react app
FROM node:20-alpine

# create a non-root user and group for running the app
RUN addgroup -S app && adduser -S -G app app

# set working directory
WORKDIR /app

# Copy package manifests first to leverage Docker layer caching
COPY package*.json ./

# Install dependencies (deterministic install). Keep this as root, then fix ownership.
RUN npm ci --prefer-offline --no-audit --progress=false

# Copy the rest of the application source
COPY . .

# Ensure the app user owns the project files
RUN chown -R app:app /app

# Switch to the non-root user for running the app
USER app

# Expose Vite dev server port
EXPOSE 5173

# Start the dev server
CMD ["npm", "run", "dev"]