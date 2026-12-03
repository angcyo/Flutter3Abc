import 'package:apk_inspector/apk_inspector.dart';
import 'package:flutter/material.dart';
import 'package:flutter3_app/flutter3_app.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/12/03
///
/// [AppInfoBean] 详情页面
class AppDetailsPage extends StatefulWidget {
  /// App Label
  final String? label;

  /// Loads the details to show.
  final Future<AppDetails?> Function() load;

  const AppDetailsPage({required this.load, this.label, super.key});

  @override
  State<AppDetailsPage> createState() => _AppDetailsPageState();
}

class _AppDetailsPageState extends State<AppDetailsPage> with AbsScrollPage {
  AppDetails? _appDetails;

  @override
  Widget build(BuildContext context) {
    final globalTheme = GlobalTheme.of(context);
    return Scaffold(
      appBar: buildAppBar(
        context,
        title: Text(widget.label ?? 'Details'),
        actions: [
          // Share button
          if (_appDetails?.sourceDir?.file().existsSync() == true)
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () async {
                // 分享文件
                final newFileName =
                    "${_appDetails?.label ?? "Base"} ${_appDetails?.versionName}.apk";
                final newCacheFilePath = await cacheFilePath(newFileName);
                _appDetails?.sourceDir?.copyToSync(newCacheFilePath);
                newCacheFilePath.shareFile();
              },
            ),
        ],
      ),
      body: FutureBuilder<AppDetails?>(
        future: _appDetails == null
            ? widget.load()
            : () async {
                return _appDetails;
              }(),
        builder: (context, s) {
          if (s.hasError) return Center(child: Text('${s.error}'));
          final d = s.data;
          _appDetails = d;
          updateState();
          if (d == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final risk = d.riskScore;
          final cert = d.signing?.currentSigners.firstOrNull;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(d.label, style: Theme.of(context).textTheme.headlineSmall),
              Text(
                '${d.packageName}  ${d.versionName ?? ''} (${d.versionCode})',
              ),
              Text(
                'SDK min ${d.minSdk} / target ${d.targetSdk} / '
                'compile ${d.compileSdk}',
              ),
              Text('Installer: ${d.installSource?.installer ?? 'unknown'}'),
              if (d.signingSchemes != null)
                Text(
                  'Schemes: ${d.signingSchemes!.map((s) => s.name).join(', ')}',
                ),
              Text(
                'dataDir: ${d.dataDir ?? 'unknown'}',
                style: globalTheme.textDesStyle,
              ),
              Text(
                'sourceDir: ${d.sourceDir ?? 'unknown'}',
                style: globalTheme.textDesStyle,
              ),
              Text(
                'firstInstallTime: ${d.firstInstallTime ?? 'unknown'}',
                style: globalTheme.textDesStyle,
              ),
              Text(
                'lastUpdateTime: ${d.lastUpdateTime ?? 'unknown'}',
                style: globalTheme.textDesStyle,
              ),
              const Divider(),
              Text('Risk score ${risk.score}/100'),
              for (final f in risk.factors) Text('  $f'),
              const Divider(),
              if (cert != null) ...[
                Text('Signer: ${cert.subject}'),
                SelectableText('SHA-256: ${cert.formattedSha256}'),
                Text('Past signers: ${d.signing!.pastSigners.length}'),
              ],
              const Divider(),
              Text('Permissions (${d.permissions.length})'),
              for (final p in d.permissions)
                ListTile(
                  dense: true,
                  title: Text(p.name),
                  subtitle: Text(
                    PermissionCatalog.describe(
                          p.name,
                          protectionLevel: p.protectionLevel?.raw,
                        ).description ??
                        '',
                  ),
                  trailing: Text(p.risk.name),
                ),
              const Divider(),
              Text('Exported components (${d.exportedComponents.length})'),
              for (final c in d.exportedComponents)
                Text(
                  '${c.kind.name}: ${c.name}'
                  '${c.isProtected ? '' : '  [no permission]'}',
                ),
            ],
          );
        },
      ),
    );
  }
}
