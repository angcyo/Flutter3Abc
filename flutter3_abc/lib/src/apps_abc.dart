import 'dart:async';

import 'package:apk_inspector/apk_inspector.dart';
import 'package:flutter/material.dart';
import 'package:flutter3_app/flutter3_app.dart';

import '../flutter3_abc.dart';
import 'base/app_details_page.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/12/03
///
/// 获取安装的所有应用列表
/// - 仅支持Android
///
/// - [AppsAbc] 应用列表页面
/// - [AppDetailsPage] 应用详情页面
class AppsAbc extends StatefulWidget {
  const AppsAbc({super.key});

  @override
  State<AppsAbc> createState() => _AppsAbcState();
}

/// - [AbsScrollPage]
/// - [RScrollPage]
/// - [BaseAbcStateMixin]
class _AppsAbcState extends State<AppsAbc>
    with
        AbsScrollPage,
        RScrollPage,
        RebuildPageTitleMixin,
        RebuildPageAppBarMixin /*, BaseAbcStateMixin*/ {
  @override
  String? getTitle(BuildContext context) {
    return super.getTitle(context)?.connect(_apps?.length.toString().wph);
  }

  @override
  List<Widget>? buildAppBarActions(BuildContext context) {
    return [
      loadAbcSvgWidget(
        _sortType == .nameSortAsc
            ? abcSvgAssets.nameSortAsc
            : abcSvgAssets.nameSortDesc,
        size: 20,
        tintColor: getAppBarForegroundColor(context),
      ).icon(() {
        _sortType = _sortType == .nameSortAsc ? .nameSortDesc : .nameSortAsc;
        startRefresh();
        rebuildAppBar();
      }),
      loadAbcSvgWidget(
        _sortType == .dateSortAsc
            ? abcSvgAssets.dateSortAsc
            : abcSvgAssets.dateSortDesc,
        size: 20,
        tintColor: getAppBarForegroundColor(context),
      ).icon(() {
        _sortType = _sortType == .dateSortAsc ? .dateSortDesc : .dateSortAsc;
        startRefresh();
        rebuildAppBar();
      }),
    ];
  }

  @override
  void initState() {
    singlePage();
    super.initState();
  }

  /// 应用列表
  List<AppInfoBean>? _apps;

  /// 应用排序方式
  AppSortType _sortType = AppSortType.nameSortAsc;

  @override
  FutureOr<dynamic> onLoadData() async {
    final apps = _apps ?? await listApps();
    apps.sort((a, b) {
      final appSummaryA = a.appSummary;
      final appSummaryB = b.appSummary;
      // 名称排序
      if (_sortType == AppSortType.nameSortAsc ||
          _sortType == AppSortType.nameSortDesc) {
        return _sortType == AppSortType.nameSortAsc
            ? appSummaryA.label.compareTo(appSummaryB.label)
            : appSummaryB.label.compareTo(appSummaryA.label);
      }
      // 日期排序
      return _sortType == AppSortType.dateSortAsc
          ? (appSummaryA.lastUpdateTime ?? DateTime.now()).compareTo(
              appSummaryB.lastUpdateTime ?? DateTime.now(),
            )
          : (appSummaryB.lastUpdateTime ?? DateTime.now()).compareTo(
              appSummaryA.lastUpdateTime ?? DateTime.now(),
            );
    });
    _apps = apps;
    loadBeanEnd(
      apps,
      null,
      (ctx, bean, index, isSelected) => AppInfoTile(appInfoBean: bean),
    );
    rebuildPageTitle();
  }
}

/// 应用信息 Tile
class AppInfoTile extends StatefulWidget {
  final AppInfoBean appInfoBean;

  const AppInfoTile({required this.appInfoBean, super.key});

  @override
  State<AppInfoTile> createState() => _AppInfoTileState();
}

class _AppInfoTileState extends State<AppInfoTile> {
  @override
  Widget build(BuildContext context) {
    final globalTheme = GlobalTheme.of(context);
    final appSummary = widget.appInfoBean.appSummary;
    //final appDetails = widget.appInfoBean.appDetails;
    return ListTile(
      title: appSummary.label
          .connect(
            " ${appSummary.versionName}".connect(
              appSummary.versionCode.toString().wph,
            ),
          )
          .text(),
      subtitle: appSummary.packageName
          .connect(
            "\n${appSummary.firstInstallTime}"
            "\n${appSummary.lastUpdateTime}",
          )
          .text(style: globalTheme.textDesStyle),
      leading: appSummary.icon?.toImageWidget(size: 40),
      onTap: () {
        buildContext?.pushWidget(
          AppDetailsPage(
            label: appSummary.label,
            load: () => details(appSummary.packageName),
          ),
        );
      },
    );
  }
}

class AppInfoBean {
  /// 应用摘要信息
  AppSummary appSummary;

  /// 应用详细信息
  /// - [AppDetails.dataDir] 应用数据目录
  /// - [AppDetails.sourceDir] 应用源目录
  AppDetails? appDetails;

  AppInfoBean({required this.appSummary, this.appDetails});
}

/// 排序方式
enum AppSortType {
  /// 名称升序
  nameSortAsc,

  /// 名称倒序
  nameSortDesc,

  /// 日期升序
  dateSortAsc,

  /// 日期倒序
  dateSortDesc,
}

//MARK: - ApkInspector

final inspector = ApkInspector();

/// List installed apps and their icons.
Future<List<AppInfoBean>> listApps({
  bool includeIcons = true,
  bool includeDetails = false,
}) async {
  final apps = <AppInfoBean>[];
  // Streams page by page; icons are loaded separately.
  await for (final app in inspector.installedAppsStream(
    pageSize: 10 /*一次获取多少数据*/,
    includeIcons: includeIcons,
  )) {
    l.d('${app.label} ${app.packageName} ${app.versionName}');
    apps.add(
      AppInfoBean(
        appSummary: app,
        appDetails: includeDetails ? await details(app.packageName) : null,
      ),
    );
  }
  //final icon = await inspector.iconOf('com.android.chrome', size: 96);
  //l.d('icon bytes: ${icon?.length}');
  return apps;
}

/// Get app details.
Future<AppDetails?> details(String packageName) async {
  try {
    final d = await inspector.appDetails(packageName);
    l.d('target ${d.targetSdk}, installer ${d.installSource?.installer}');
    l.d('debuggable ${d.flags.debuggable}');
    for (final cert in d.signing?.currentSigners ?? const <CertificateInfo>[]) {
      l.d('${cert.subject} ${cert.formattedSha256}');
    }
    for (final p in d.permissions) {
      final entry = PermissionCatalog.describe(
        p.name,
        protectionLevel: p.protectionLevel?.raw,
      );
      l.d(
        '${p.name} granted=${p.granted} ${p.risk.name}: '
        '${entry.description}',
      );
    }
    for (final c in d.exportedComponents.where((c) => !c.isProtected)) {
      l.d('open ${c.kind.name}: ${c.name}');
    }
    final risk = d.riskScore;
    l.d('risk ${risk.score}/100');
    risk.factors.forEach(l.d);
    return d;
  } on ApkInspectorException catch (e) {
    if (e.code == ApkInspectorErrorCode.notFound) {
      l.d('Not installed or not visible to this app.');
    }
    return null;
  } catch (e, s) {
    l.e(e, stack: s);
    return null;
  }
}

/// Inspect an APK file.
Future<AppDetails> apkFile(String path) async {
  final d = await inspector.inspectApkFile(path);
  l.d('${d.label} ${d.versionName} schemes: ${d.signingSchemes}');
  const pinned =
      '6973d591ad0002d66bcc0d4a30b080bbaec4627dbeee67e59d9c91378176723f';
  final ok =
      d.signing?.currentSigners.any(
        (c) => CertificateFingerprint.matches(c.sha256, pinned),
      ) ??
      false;
  l.d('signed by the expected key: $ok');
  return d;
}
