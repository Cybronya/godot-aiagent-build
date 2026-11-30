# Art Collector（外网美术素材采集链）

## 用途

从 OpenGameArt.org 采集 2D 美术素材，维护下载台账，盘点素材，并把素材整理成可被 Godot 项目引用的资源库。

流水线：

```text
list_search / fetch_oga  →  art-source（暂存区 + 下载台账）
                                  ↓
analyze_assets            →  inventory.json / INVENTORY.md
                                  ↓
organize_library          →  plan.json / PLAN.md（只出方案，不落盘）
                                  ↓
apply_plan                →  art-library（成品库）
```

## 数据目录（不入 Git，不进 Godot 项目目录）

| 目录 | 云端路径 | 内容 |
|---|---|---|
| 暂存区 | `~/work/art-source` | 原始下载包、解压结果、MANIFEST.json、catalog.json、inventory.json |
| 成品库 | `~/work/art-library` | 按 spritesheet / tileset / character / icon / font / vfx 分类的素材 |

素材二进制刻意放在仓库之外：Godot 会导入项目目录内的全部 PNG，近万张图会让导入流程长时间卡死。

## 环境变量

| 变量 | 默认值 | 说明 |
|---|---|---|
| `ART_SOURCE_ROOT` | 脚本上级目录 | 暂存区根目录 |
| `ART_LIBRARY_ROOT` | `ART_SOURCE_ROOT` 同级的 `art-library` | 成品库根目录 |
| `GODOT_PROJECT_ROOT` | 脚本上三级目录 | Godot 项目根，用于 `res://` 路径换算 |

集群标准用法：

```bash
export ART_SOURCE_ROOT=~/work/art-source
export ART_LIBRARY_ROOT=~/work/art-library
export GODOT_PROJECT_ROOT=~/work/game
```

## 依赖

- Python 3.11+
- requests、PyYAML
- Pillow（切图 / 预览必需）
- py7zr（`.7z` 素材包解压必需）

## 工具清单

| 脚本 | 作用 | 关键参数 |
|---|---|---|
| `list_search.py` | 列出 OGA 搜索结果页条目与 slug | `[pages] [per_page]`，`per_page` 用站点页大小 24 |
| `fetch_oga.py` | 按 MANIFEST 批量下载、解压、校验缓存 | `--workers N`、`--max-file-mb`、`--max-pack-mb` |
| `build_catalog.py` | 重建 catalog.json 下载台账 | `--pages N --per-page M --query` |
| `analyze_assets.py` | 盘点暂存区，产出 inventory.json / INVENTORY.md | 无 |
| `organize_library.py` | 生成整理方案 plan.json / PLAN.md | 无 |
| `apply_plan.py` | 执行整理方案，默认干跑 | `--execute` 真正落盘，`--keep-staging` 保留暂存文件 |
| `slice_sheet.py` | 自动检测图集网格并切帧 | `DETECT <sheet>` 检测；`SPRITEFRAMES` / `PACK` 等模式切分 |
| `preview_sheet.py` | 生成带标注的图集预览图 | `--cell --cols --scale --out` |

## 安全约束

- `apply_plan.py` 默认干跑，必须显式 `--execute` 才会移动文件。
- 目标文件已存在时跳过，不覆盖。
- `fetch_oga.py` 按 Content-Length 判定缓存完整性，缺文件自动重下；已解压目录不重复解压。
- 采集内容遵循各素材包自身的许可证，署名信息保留在 `art-source/<pack>/ATTRIBUTION.md`，随包分发时必须一并保留。

## 已验证素材包

| 包 | 作者 | 许可证 |
|---|---|---|
| a-platformer-in-the-forest | Buch | CC0 |
| zelda-like-tilesets-and-sprites | ArMM1998 | CC0 |
| dungeon-crawl-32x32-tiles | Chris Hamons | CC0 |
| tiny-16-basic | Sharm | CC-BY 3.0/4.0 + OGA-BY 3.0 |
| 700-rpg-icons | Lorc | CC-BY 3.0 |
| dawnlike-16x16-universal-rogue-like-tileset-v181 | DragonDePlatino | CC-BY 4.0 |

## 云端实测（2026-11-30，集群 cancon）

- `fetch_oga.py --workers 8`：6/6 素材包处理完成，缺失文件自动补下（108–205 KB/s），5 个文件命中缓存校验。
- `build_catalog.py --pages 1 --per-page 24`：`done=6 partial=0 pending=18`。
- `analyze_assets.py`：`packs: 6`，产出 inventory.json / INVENTORY.md。
- `organize_library.py`：产出 plan.json / PLAN.md。
- `apply_plan.py`：干跑输出全部 `EXISTS ... (skipped)`，`0 units ok, 0 failed`。
- `slice_sheet.py DETECT` / `preview_sheet.py`：Pillow 链路出图正常。
