FROM golang:1.21-alpine AS builder

WORKDIR /app

# 配置Alpine阿里云镜像源（国内加速）
RUN echo "https://mirrors.aliyun.com/alpine/v3.18/main/" > /etc/apk/repositories && \
    echo "https://mirrors.aliyun.com/alpine/v3.18/community/" >> /etc/apk/repositories

# 安装git（Go模块需要git来下载某些依赖）
RUN apk add --no-cache git

# 配置Go模块代理（国内加速）
ENV GOPROXY=https://goproxy.cn,direct
ENV GO111MODULE=on
ENV GOSUMDB=off
ENV CGO_ENABLED=0

# 先复制依赖文件
COPY go.mod go.sum ./

# 下载依赖（显示详细进度）
RUN go mod download -x

# 添加 bcrypt 依赖（兼容 Go 1.21）
RUN go get golang.org/x/crypto@v0.14.0

# 复制源代码
COPY . .

# 清理模块缓存并重新整理
RUN go mod tidy

# 编译（显示详细错误信息）
RUN CGO_ENABLED=0 GOOS=linux go build -v -o main ./cmd/server/main.go

FROM alpine:latest

# 配置Alpine阿里云镜像源（国内加速）
RUN echo "https://mirrors.aliyun.com/alpine/v3.18/main/" > /etc/apk/repositories && \
    echo "https://mirrors.aliyun.com/alpine/v3.18/community/" >> /etc/apk/repositories && \
    apk --no-cache add ca-certificates

WORKDIR /root/

COPY --from=builder /app/main .
COPY --from=builder /app/configs ./configs
COPY --from=builder /app/static ./static

EXPOSE 8080

CMD ["./main"]
