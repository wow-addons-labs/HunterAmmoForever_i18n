# Hunter Ammo Forever i18n

`HunterAmmoForever` 的本地化插件（当前为简体中文），以**独立插件**的形式实现：

- 不修改 `HunterAmmoForever` 目录下的任何文件；
- 上游发布新版本时，直接覆盖 `HunterAmmoForever` 即可，汉化不受影响；
- 通过 TOC 的 `## Dependencies: HunterAmmoForever` 保证先加载上游、再加载本插件；
- 仓库的 Release 会**把上游原版和本插件打包成一个压缩包**，解压即可使用。

上游项目：https://www.curseforge.com/wow/addons/hunter-ammo-forever

## 覆盖范围

- 状态条文字：`120 箭矢 / 子弹 / 弹药` 以及零弹药时的 `0 弹药`；
- 鼠标提示：武器、所需弹药、已装填、总计、弹药袋空位、自动购买状态、操作提示；
- 低弹药警告：屏幕消息、聊天消息、“拖动以移动”提示；
- 自动购买：所有聊天反馈、价格（金/银/铜）、购买确认弹窗；
- 设置界面：六个页面（显示、低弹药警告、屏幕消息、自动购买与装备、状态条文字、状态条外观）的页面名、标题、复选框、滑块、按钮、下拉选项和全部说明文字；
- 下拉列表（字体 / 声音 / 数量等）中的选项文字；字体名、声音名属于媒体资源名，保持英文；
- Broker（LibDataBroker）数据对象的标签/显示文字，以及 Bazooka 等 Broker 插件的鼠标提示。

存档键、逻辑键、字体/声音的媒体名不做翻译，因此不会破坏配置和 LibSharedMedia 查找。

## 精确补满（默认开启）

上游的“补满（Fill quiver / ammo pouch）”模式只按商人整组数量购买：空位不是整组倍数时会少买，空位小于一组时干脆不买。本插件接管这一条路径，做到**精确到件**：

- 只在“上游自动购买已勾选 + 数量选择‘补满’”时生效；200 / 400 / 600 / 800 模式完全保持上游行为；
- 空位按“匹配弹药袋的空槽 × 最大堆叠 + 同名未满堆叠余量”计算；
- 按商人允许的单次最大堆叠分块购买，**最后一块可以是零头**（例如空位 550、每组 200 → 200 + 200 + 150）；
- 金币不足时能买多少买多少；库存不够时按库存封顶；
- 不改 `HunterAmmoForever` 的任何文件。打开商人时只在本会话内临时把上游的 `autoBuy` 置为 `false`，让上游的自动购买直接返回；关闭商人或退出登录时恢复原值（商人窗口打开期间，上游设置页的“自动购买”可能暂时显示为关闭，关窗后恢复）；
- 确认框、低级弹药提醒、选弹规则（最便宜 / 最高等级）都沿用上游设置。

花费按“件数 × 单价”估算（向上取整到铜），实际扣款以客户端为准；如果发现零头购买扣款异常，输入 `/hafi18n fill off` 即可退回上游行为。

## 安装

方式一（推荐）：从 Releases 下载 `HunterAmmoForever-<上游版本>-i18n.zip`，解压后把
`HunterAmmoForever` 和 `HunterAmmoForever_i18n` 两个文件夹一起放进 `Interface\AddOns\`。

方式二：已经装好上游 `HunterAmmoForever` 的，只把 `HunterAmmoForever_i18n`
文件夹放进 `Interface\AddOns\` 即可。

## 已知限制

- 插件列表里的插件名来自上游 TOC，仍是 `Hunter Ammo Forever`；
- 如果客户端支持现代下拉菜单（`WowStyle1DropdownTemplate`），菜单项由暴雪菜单系统绘制，无法逐项替换，可能仍显示英文；本服务器客户端走的是插件自带的滚动选择列表，已覆盖；
- 上游若把某些文本改成图片或把字符串拼进不可拦截的 API，这部分无法汉化。

## 自动更新与发布

`.github/workflows/bundle-release.yml` 会每天检查一次 CurseForge 上游：

1. 读取 `hunter-ammo-forever` 的最新正式版文件；
2. 下载上游压缩包，从 TOC 解析版本号；
3. 如果同版本还没发布过，就把上游原版 + `HunterAmmoForever_i18n` 一起打包；
4. 用**与上游版本同名的 tag**（如 `v2.8.0`）创建 Release，资产名为
   `HunterAmmoForever-<版本>-i18n.zip`。

手动触发 workflow 时勾选 `force`，可以在上游版本不变的情况下重新打包（用于本地化词条更新）。

## 上游更新后的维护流程

1. Release 包自动跟进上游版本；
2. 进游戏输入 `/hafi18n`，如果显示的上游版本与当前不一致，说明有新版本需要核对；
3. 输入 `/hafi18n missing` 查看没有命中的英文文本；
4. 把缺少的词条补进 `Localization.lua` 的 `ns.L` 表，动态文本补进 `RULES`；
5. 更新 `Localization.lua` 里的 `ns.UPSTREAM_VERSION` 和三个 TOC 的 `## X-Upstream-Version`；
6. 提交后手动触发 workflow 并勾选 `force`，刷新同版本 Release 资产。

`/hafi18n missing` 记录的是运行期间实际出现过的未翻译文本，不会误报已经翻译的内容。

## 命令

| 命令 | 说明 |
| --- | --- |
| `/hafi18n` | 显示本地化版本、上游版本、未翻译条目数量和精确补满开关 |
| `/hafi18n missing` | 列出运行期间收集到的未翻译英文文本 |
| `/hafi18n fill on` | 开启精确补满（默认开启） |
| `/hafi18n fill off` | 关闭精确补满，退回上游的整组购买 |
| `/hafi18n fill` | 查看精确补满当前状态 |
| `/hafzh` | 同上，兼容旧命令 |
