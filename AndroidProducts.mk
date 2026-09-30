#
# Copyright (C) 2022 The TWRP Open Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

PRODUCT_MAKEFILES := $(LOCAL_DIR)/twrp_xaga.mk

# Android 16 (AOSP) 的 lunch 使用 <product>-<release>-<variant> 三段式：
# release 必须是 release_config（TWRP 16 用 bp2a，见 vendor/twrp/vars/aosp_target_release）。
COMMON_LUNCH_CHOICES := twrp_xaga-bp2a-eng