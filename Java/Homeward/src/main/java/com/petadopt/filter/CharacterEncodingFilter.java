package com.petadopt.filter;

import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import java.io.IOException;

/**
 * 全局字符编码过滤器。
 * 拦截所有请求 ("/*")，强制将请求的字符编码设置为 UTF-8。
 * 这样可以解决所有 POST 表单提交（包括文件上传、新增/编辑宠物、登录等）中的中文乱码问题。
 */
@WebFilter("/*")
public class CharacterEncodingFilter implements Filter {

    // 存储初始化参数中的编码值，这里硬编码为 UTF-8
    private String encoding = "UTF-8";

    /**
     * Filter 的核心方法，处理请求。
     */
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        // 设置请求的字符编码
        // 确保请求到达任何 Servlet 之前，其参数已经被解析为 UTF-8
        if (request.getCharacterEncoding() == null) {
            request.setCharacterEncoding(encoding);
        }



        // 继续请求链，将请求交给下一个 Filter 或目标 Servlet (如 PetServlet)
        chain.doFilter(request, response);
    }

    /**
     * 初始化方法，由容器调用。
     */
    public void init(FilterConfig filterConfig) throws ServletException {
        // 如果需要从 web.xml 或注解中读取配置，可以在这里读取
        // String configEncoding = filterConfig.getInitParameter("encoding");
        // if (configEncoding != null) {
        //     this.encoding = configEncoding;
        // }
    }

    /**
     * 销毁方法，由容器调用。
     */
    public void destroy() {
        // 释放资源
    }
}