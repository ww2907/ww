package com.fenglin.springboottest.service;

import com.fenglin.springboottest.controller.dto.UserAddressRequest;
import com.fenglin.springboottest.controller.dto.UserProfileUpdateRequest;
import com.fenglin.springboottest.vo.UserAddressVO;
import com.fenglin.springboottest.vo.UserProfileVO;

import java.util.List;

/**
 * 个人资料 + 收货地址业务。account 一律来自登录态，禁止信任请求体参数。
 */
public interface UserProfileService {

    UserProfileVO getProfile(String account);

    UserProfileVO updateProfile(UserProfileUpdateRequest req, String account);

    List<UserAddressVO> listAddresses(String account);

    UserAddressVO addAddress(UserAddressRequest req, String account);

    UserAddressVO updateAddress(Long id, UserAddressRequest req, String account);

    void removeAddress(Long id, String account);

    UserAddressVO setDefault(Long id, String account);
}
