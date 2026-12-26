![graphify_banner](https://github.com/user-attachments/assets/ff14b1f9-c1f6-4684-ad3e-8ce0b822b7d2)

<a href="https://pub.dartlang.org/packages/graphify"><img alt="Pub Package" src="https://img.shields.io/pub/v/graphify.svg"></a>
<a href="https://pub.dev/packages/graphify"><img alt="GitHub Repo stars" src="https://img.shields.io/github/stars/handgull/graphify"></a>
<a href="https://github.com/handgull/graphify/issues?q=is%3Aissue+is%3Aclosed"><img src="https://img.shields.io/github/issues-closed-raw/handgull/graphify" alt="GitHub closed issues"></a>
<a href="https://github.com/handgull/graphify/issues"><img src="https://img.shields.io/github/issues/handgull/graphify" alt="GitHub open issues"></a>
<a href="https://github.com/handgull/graphify/graphs/contributors"><img alt="GitHub contributors" src="https://img.shields.io/github/contributors/handgull/graphify"></a>
<a href="https://github.com/handgull/graphify/issues"><img src="https://img.shields.io/badge/contributions-welcome-brightgreen.svg?style=flat" alt="Contributing"></a>

# GRAPHIFY
> A data visualization charts library, based on Apache Echarts, able to build advanced charts like WebGL 3D, Bar, Line, Candlestick, Radar, Graph, Tree  etc.
> <br /><br />
> A Flutter package that serves as a bridge to [Apache ECharts](https://echarts.apache.org/) for creating interactive charts and data visualizations in your Flutter applications.

| ![graph_webkit_dep](https://github.com/user-attachments/assets/2ce1808d-a542-4295-9e3a-4918bcf6053e)   | ![bar_3d_chart](https://github.com/user-attachments/assets/6d50d560-ee8e-4f39-99c4-dc271ba2556c) |
|:--------------------------------------------------------------------:|:--------------------------------------------------------------------:|
| ![candle_stick_brush](https://github.com/user-attachments/assets/668c6fef-4068-48d8-9a49-fe00c47ef946) | ![all](https://github.com/user-attachments/assets/f5890466-0d33-47a2-8603-44b152188814) |

> [See demo](https://warioddly.github.io/graphify/) <br />
> [Echarts Examples](https://echarts.apache.org/examples/en/index.html) <br />
> [Pub.dev](https://pub.dev/packages/graphify) <br />

## Content
> [Features](#features) <br />
> [Installation](#installation) <br />
> [Quick Start](#quick-start) <br />
> [Parameters and Settings](#parameters-and-settings) <br />
> [Documentation and Support](#documentation-and-support) <br />
> [License](#license) <br />
> [Contributing](#contributing) <br />


## Features

- **Apache ECharts Integration:** Leverage the full power of Apache ECharts directly within your Flutter app.
- **Flexible Configuration:** Pass chart configurations as JSON-like maps to render interactive visualizations.
- **All ECharts Features:** See [what ECharts can do](https://echarts.apache.org/en/feature.html).


## Installation
```yaml
dependencies:
  graphify:
    git: https://github.com/handgull/graphify.git
```
This is a fork of [warioddly/graphify](https://github.com/warioddly/graphify), which published the versions on pub.dev, up to 1.2.1.

## Quick Start
### Basic Example
A bar chart:
```dart
import 'package:flutter/widgets.dart';
import 'package:graphify/graphify.dart';

class BasicBarChart extends StatelessWidget {
  const BasicBarChart({super.key});

  @override
  Widget build(BuildContext context) {
    return const GraphifyView(
      initialOptions: {
        'xAxis': {
          'type': 'category',
          'data': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
        },
        'yAxis': {'type': 'value'},
        'series': [
          {
            'type': 'bar',
            'data': [120, 200, 150, 80, 70, 110, 130],
          },
        ],
      },
    );
  }
}
```

### Updating the chart
Give the view a `GraphifyController`, held by your `State`, and dispose it with the `State`:
```dart
final controller = GraphifyController();

GraphifyView(controller: controller, initialOptions: options);

await controller.update({
  'series': [
    {'data': [90, 120, 210, 60, 100, 80, 150]},
  ],
});

controller.dispose();
```

The [example app](https://github.com/handgull/graphify/tree/main/example) has more charts.

## Parameters and Settings
`initialOptions` and `controller.update(...)` take the chart's [ECharts options](https://echarts.apache.org/en/option.html#title) as a JSON-like map. Updates sent before the chart has loaded wait for it and apply in order.

- `theme`: a registered theme name (`'dark'`, the default, or `'default'`), a theme object, or `null`.
- `renderer`: `GraphifyRenderer.canvas` (the default) or `GraphifyRenderer.svg`.
- `echartsGl`: loads echarts-gl (3D and GL components and series). Charts whose `initialOptions` use them load it on their own; set it when they only arrive later, through `controller.update(...)`.
- `onCreated`: called once the chart is ready to be driven by its controller.
- `onConsoleMessage`: receives the chart page's console messages (errors only, on the web).

### Chart events
`controller.chartClickedEvent` streams every click, with the fields ECharts reports (`componentType`, `seriesName`, `name`, `dataIndex`, `value`...):

```dart
controller.chartClickedEvent.listen((event) => print(event['name']));
```

### Platforms
Android, iOS, macOS and web. Outside the web, Graphify renders through [`webview_flutter`](https://pub.dev/packages/webview_flutter), which has no Windows or Linux implementation: an app targeting those can add one that implements its platform interface.

## Documentation and Support
See the [ECharts documentation](https://echarts.apache.org/en/option.html) for every option, and the [GitHub repository](https://github.com/handgull/graphify) for source code, issues and contributions.

## License
This project is licensed under the [MIT License](https://github.com/handgull/graphify/blob/main/LICENSE).

## Contributing
We welcome your contributions!

1. Fork the repository and create a branch for your changes.
   The Flutter version is pinned in `mise.toml`: install [mise](https://mise.jdx.dev/installing-mise.html), then run `mise trust && mise install`
   (without an activated shell, prefix commands with `mise exec --`; to upgrade, `mise use flutter@x.x.x`).
2. Commit your changes with clear messages.
3. Open a pull request describing your work.

For bug reports or feature requests, please open an issue.

Thank you!
