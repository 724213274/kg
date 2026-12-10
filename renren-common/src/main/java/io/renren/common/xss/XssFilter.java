/**
 * Copyright (c) 2018 人人开源 All rights reserved.
 *
 * https://www.renren.io
 *
 * 版权所有，侵权必究！
 */

package io.renren.common.xss;

import jakarta.servlet.*;
import jakarta.servlet.http.HttpServletRequest;

import java.io.IOException;

/**
 * XSS过滤
 * @author Mark sunlightcs@gmail.com
 */
public class XssFilter implements Filter {

	@Override
	public void init(FilterConfig config) {
	}

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
		HttpServletRequest httpRequest = (HttpServletRequest) request;
		String path = httpRequest.getRequestURI().substring(httpRequest.getContextPath().length());

		// 笔记模块包含富文本 HTML，不能把整个 JSON 请求体交给 Jsoup 处理，
		// 否则 JSON 会被当成 HTML 重排导致解析失败；富文本在 NoteServiceImpl 中单独过滤。
		if (path.startsWith("/note")) {
			chain.doFilter(request, response);
			return;
		}

		XssHttpServletRequestWrapper xssRequest = new XssHttpServletRequestWrapper(httpRequest);
		chain.doFilter(xssRequest, response);
	}

	@Override
	public void destroy() {
	}

}
