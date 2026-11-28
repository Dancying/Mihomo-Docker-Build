# 使用指南

本项目总是以 **podman** 命令运行 `ghcr.io/dancying/mihomo:latest` 镜像，可自行替换为 docker 命令。  


## 快速运行

执行以下命令快速运行一个新的容器。  

```sh
#!/bin/bash

SUB_URL=""
read -p "Enter SUB_URL: " input_sub_url
[[ "$input_sub_url" =~ ^https?:// ]] && SUB_URL="$input_sub_url"

podman rm -f mihomo 2>/dev/null

podman run -d \
  --name mihomo \
  -p 7890:7890 \
  -p 9090:9090 \
  -v mihomo_data:/config:Z \
  -e SUB_URL="$SUB_URL" \
  -e USE_PROXYSCOTCH="false" \
  -e MIXED_PORT=7890 \
  -e ALLOW_LAN="true" \
  -e WEBUI_SECRET="0000" \
  ghcr.io/dancying/mihomo:latest
```

建议将以上命令保存为 `run-mihomo.sh` 脚本，以后可以按需重复运行。  

命令中使用 `mihomo_data` 卷持久化数据，后续重复运行命令时无需提供订阅链接地址。  

如果无法拉取配置文件，则将 `USE_PROXYSCOTCH` 变量值改为 `true` 后再次运行。  

运行容器后执行以下命令测试代理状态，若无法连接则前往网页控制台切换代理节点后重新测试。  

```sh
curl -I -sS --connect-timeout 5 -m 10 -L -x http://127.0.0.1:7890 https://www.google.com
```

<img src="./images/quick-run-container.png"><br>


## 虚拟网卡

按照以下步骤执行命令将以绑定虚拟网卡的模式运行容器 **（开启 TUN 模式）** 。  

1. 切换为 root 用户：  
    ```sh
    su -
    ```
2. 创建 podman 挂载卷用于持久化容器数据：  
    ```sh
    podman volume create mihomo_data
    ```
3. 查询 `mihomo_data` 挂载卷目录路径：  
    ```sh
    podman volume inspect mihomo_data
    ```
4. 创建 `EXTRA_CONFIG_REPLACE` 变量所需的 `extra.yaml` 文件：  
    ```sh
    vi /var/lib/containers/storage/volumes/mihomo_data/_data/extra.yaml
    ```
    在 vi 文件编辑窗口中粘贴以下内容，然后按下 Esc 键并输入 `:wq` 保存文件：  
    ```yaml
    tun:
      enable: true
      stack: mips
    ```
5. 执行以下命令以 TUN 模式运行容器：  
    ```sh
    #!/bin/bash

    SUB_URL=""
    read -p "Enter SUB_URL: " input_sub_url
    [[ "$input_sub_url" =~ ^https?:// ]] && SUB_URL="$input_sub_url"

    podman rm -f mihomo 2>/dev/null

    podman run -d \
      --name mihomo \
      --privileged \
      --net=host \
      -v mihomo_data:/config:Z \
      -e SUB_URL="$SUB_URL" \
      -e USE_PROXYSCOTCH="true" \
      -e MIXED_PORT=7890 \
      -e ALLOW_LAN="true" \
      -e WEBUI_SECRET="0000" \
      -e EXTRA_CONFIG_REPLACE="/config/extra.yaml" \
      ghcr.io/dancying/mihomo:latest
    ```
6. 验证 TUN 模式是否成功开启：  
    ```sh
    curl -sS -m 5 https://www.cloudflare.com/cdn-cgi/trace
    ```

<img src="./images/tun-mode-container-run.png"><br>
<img src="./images/tun-mode-container-verify.png"><br>


## 网页控制

执行以下命令，将获取到的链接地址在浏览器打开。  

```sh
echo "http://$(ip route get 1.1.1.1 | awk '{print $7}'):9090/ui"
```

> [!TIP]  
> 注意放行防火墙端口，需要同时放行 9090 端口和 7890 端口（容器运行命令中 -p 参数使用的端口）。  

<img src="./images/web-control-login.png"><br>

