# testS_supplemental — talkless issue 归档缺陷跟踪用例

来源：`~/Downloads/contract`（talkless contract bughunt，规格 v2 × cangjie_stdx PR#952）覆盖分析中发现的 5 个套件未覆盖缺陷场景。每个 issue 复用其**缺陷极性复现件**（原样保留复现主体，仅适配 HLT 注释头与执行指令），不拆分对照件。

## 判定规则（已与主套件统一）

本目录用例与主套件（TC-A~H）一致，断言**规格正确行为**：

- **FAIL = 缺陷在场**（当前状态：5/5 FAIL，5 个缺陷全部复现）
- **PASS = 缺陷已修复**——任一用例翻绿即为对应 issue 的修复信号；若规格侧另有裁决（如 issue 04 判定为设计并修订规格），按用例头注释翻转断言或退役

与 talkless 原复现件的"缺陷在场 PASS"极性相反：适配时已将断言翻转为规格正确预期（复现主体原样保留，S-02/04/05 补平凡 main、S-03 由运行形态改为负面编译形态）。

## 用例 ↔ issue 映射

| 用例 | issue | 缺陷 ID | 严重度 | 类型 | 跟踪锚点 |
|---|---|---|---|---|---|
| TC-S-01_global_name_silent_rewrite.cj | 01 函数级辅助变量×全局同名静默改写 | F-d5237aee5309a76c | High | 运行期 | 运行输出含 `BUG_TRIGGERED` |
| TC-S-02_extend_inherit_param_rename.cj | 02 extend 继承契约无参数重命名 | F-887d7649ad292ee9 | High | 编译期 | 编译报 `undeclared identifier 'n'` |
| TC-S-03_variable_init_dot_spelling_bypass.cj | 03 类级初始值点号拼写绕过成员函数禁令 | F-a4fa529c74642078 | Medium | 运行期 | 编译通过且运行输出含 `BUG_TRIGGERED` |
| TC-S-04_bodiless_member_forces_type_contract.cj | 04 无体成员契约强制类型带 @Contract | F-8f79ffe291020680 | Medium | 编译期 | 编译报 `cannot annotate a function without a body` |
| TC-S-05_local_shadow_false_reject.cj | 05 局部变量与辅助变量同名被误拒 | F-3b0c4366045a1472 | Medium | 编译期 | 编译报 `is shadowed by a local declaration` |

## 与主套件失败清单的关系

- TC-S-01/02/05 场景在主套件中**无对应测试点**（完全缺口）
- TC-S-03 与主套件 TC-D-10（this 拼写）互补：覆盖类名点号拼写绕过变体
- TC-S-04 与主套件类别 7（TC-E-05~10，有体成员+成员级 inherits 被要求外围类型契约）同族不同触发
- 06 号静态审计 16 项中可单文件承载的变体（F-459 点号绕过、F-fe19 重命名撞名、F-1ae0 构造函数契约继承等）未在本批展开，留待后续按需补充

## 运行基线（本机 mac vintage，2026-11-30）

见 `FAILURE_TRACKING.md` 及下方基线记录。每次库升级后重跑本目录，PASS→FAIL 翻转即为对应 issue 的修复信号。

## 运行基线（本机 mac vintage，2026-11-30，统一判定后）

**5/5 全部 FAIL —— 5 个缺陷在本机 vintage 全部复现**（与 Windows nightly 20261124001016 基线同症）：

| 用例 | 结果 | 失败实证（因缺陷而败） |
|---|---|---|
| TC-S-01 | FAIL | 运行输出 `readGlobal=1 global=42`（应读全局 42），`scan readGlobal=42` 未命中、BUG_TRIGGERED 在场 |
| TC-S-02 | FAIL | 编译 rc=1 报 `undeclared identifier 'n'`（合法改参名被拒） |
| TC-S-03 | FAIL | 编译 rc=0（点号拼写绕过成功，应报错而未报），初始值禁令断言未命中 |
| TC-S-04 | FAIL | 编译 rc=1 报 `cannot annotate a function without a body`（合法声明被拒） |
| TC-S-05 | FAIL | 编译 rc=1 报 `is shadowed by a local declaration`（合法同名被拒） |

**跟踪信号**：任一用例转为 PASS = 对应缺陷已修复；全部修复后本目录清零。
