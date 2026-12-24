import 'package:flutter/material.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';

class SimulatedQrCode extends StatelessWidget {
  const SimulatedQrCode({
    required this.data,
    super.key,
    this.size = 160,
  });

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _QrMatrixPainter(data: data),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            data,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.primaryRed,
                  letterSpacing: 0.8,
                ),
          ),
          Text(
            'Simulated QR Label',
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _QrMatrixPainter extends CustomPainter {
  _QrMatrixPainter({required this.data});

  final String data;
  static const int _gridSize = 21;

  bool _isFinderCell(int row, int col) {
    final inTopLeft = row < 7 && col < 7;
    final inTopRight = row < 7 && col >= _gridSize - 7;
    final inBottomLeft = row >= _gridSize - 7 && col < 7;
    return inTopLeft || inTopRight || inBottomLeft;
  }

  void _drawFinder(Canvas canvas, double cell, int originRow, int originCol) {
    final outerPaint = Paint()..color = AppColors.textPrimary;
    final innerWhite = Paint()..color = AppColors.white;
    final centerPaint = Paint()..color = AppColors.primaryRed;

    canvas.drawRect(
      Rect.fromLTWH(originCol * cell, originRow * cell, cell * 7, cell * 7),
      outerPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        (originCol + 1) * cell,
        (originRow + 1) * cell,
        cell * 5,
        cell * 5,
      ),
      innerWhite,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        (originCol + 2) * cell,
        (originRow + 2) * cell,
        cell * 3,
        cell * 3,
      ),
      centerPaint,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / _gridSize;
    final darkPaint = Paint()..color = AppColors.textPrimary;

    _drawFinder(canvas, cell, 0, 0);
    _drawFinder(canvas, cell, 0, _gridSize - 7);
    _drawFinder(canvas, cell, _gridSize - 7, 0);

    var seed = 17;
    for (final codeUnit in data.codeUnits) {
      seed = (seed * 31 + codeUnit) & 0x7fffffff;
    }

    for (var row = 0; row < _gridSize; row++) {
      for (var col = 0; col < _gridSize; col++) {
        if (_isFinderCell(row, col)) {
          continue;
        }
        if ((row == 7 && col < 8) ||
            (col == 7 && row < 8) ||
            (row == 7 && col >= _gridSize - 8) ||
            (col == _gridSize - 8 && row < 8) ||
            (row == _gridSize - 8 && col < 8) ||
            (col == 7 && row >= _gridSize - 8)) {
          continue;
        }
        seed = (seed * 1103515245 + 12345 + row * 19 + col * 37) & 0x7fffffff;
        if ((seed >> 16) % 2 == 0) {
          canvas.drawRect(
            Rect.fromLTWH(col * cell, row * cell, cell, cell),
            darkPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrMatrixPainter oldDelegate) {
    return oldDelegate.data != data;
  }
}
