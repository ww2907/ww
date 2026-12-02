package com.fenglin.springboottest.controller;

import com.fenglin.springboottest.common.AuthContext;
import com.fenglin.springboottest.common.Result;
import com.fenglin.springboottest.controller.dto.UserAddressRequest;
import com.fenglin.springboottest.controller.dto.UserProfileUpdateRequest;
import com.fenglin.springboottest.service.UserProfileService;
import com.fenglin.springboottest.vo.UserAddressVO;
import com.fenglin.springboottest.vo.UserProfileVO;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * 个人资料 + 收货地址接口。身份取自服务端令牌，忽略请求里的 account。
 */
@RestController
@RequestMapping("/api/users")
public class UserProfileController {

    private final UserProfileService userProfileService;

    public UserProfileController(UserProfileService userProfileService) {
        this.userProfileService = userProfileService;
    }

    @GetMapping("/profile")
    public Result<UserProfileVO> getProfile() {
        return Result.success(userProfileService.getProfile(AuthContext.requireAccount()));
    }

    @PutMapping("/profile")
    public Result<UserProfileVO> updateProfile(@RequestBody UserProfileUpdateRequest req) {
        return Result.success(userProfileService.updateProfile(req, AuthContext.requireAccount()));
    }

    @GetMapping("/addresses")
    public Result<List<UserAddressVO>> listAddresses() {
        return Result.success(userProfileService.listAddresses(AuthContext.requireAccount()));
    }

    @PostMapping("/addresses")
    public Result<UserAddressVO> addAddress(@RequestBody UserAddressRequest req) {
        return Result.success(userProfileService.addAddress(req, AuthContext.requireAccount()));
    }

    @PutMapping("/addresses/{id}")
    public Result<UserAddressVO> updateAddress(@PathVariable Long id, @RequestBody UserAddressRequest req) {
        return Result.success(userProfileService.updateAddress(id, req, AuthContext.requireAccount()));
    }

    @DeleteMapping("/addresses/{id}")
    public Result<Void> removeAddress(@PathVariable Long id) {
        userProfileService.removeAddress(id, AuthContext.requireAccount());
        return Result.success();
    }

    @PostMapping("/addresses/{id}/default")
    public Result<UserAddressVO> setDefault(@PathVariable Long id) {
        return Result.success(userProfileService.setDefault(id, AuthContext.requireAccount()));
    }
}
