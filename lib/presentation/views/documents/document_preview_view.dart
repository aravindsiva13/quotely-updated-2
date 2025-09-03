// lib/presentation/views/documents/document_preview_view.dart - DOCUMENT PREVIEW SCREEN
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:typed_data';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../viewmodels/document_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/document_preview_service.dart';
import '../../../core/services/pdf_service.dart';
import '../../../core/services/email_service.dart';
import '../../../core/utils/navigation_utils.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/common/loading_overlay.dart';
import '../../../data/models/document.dart';

class DocumentPreviewView extends StatefulWidget {
  final Document document;
  final bool showActions;

  const DocumentPreviewView({
    super.key,
    required this.document,
    this.showActions = true,
  });

  @override
  State<DocumentPreviewView> createState() => _DocumentPreviewViewState();
}

class _DocumentPreviewViewState extends State<DocumentPreviewView>
    with TickerProviderStateMixin {
  DocumentPreview? _preview;
  bool _isLoading = true;
  String? _error;
  
  // Preview modes
  PreviewMode _currentMode = PreviewMode.html;
  
  // PDF view controller
  PDFViewController? _pdfController;
  int _currentPage = 0;
  int _totalPages = 0;
  
  // HTML view controller
  late WebViewController _webController;
  
  // Animation controllers
  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;
  
  // Zoom and scroll
  final TransformationController _transformationController = TransformationController();

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeWebController();
    _generatePreview();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  void _initializeAnimations() {
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fabAnimation = CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.easeInOut,
    );
    _fabAnimationController.forward();
  }

  void _initializeWebController() {
    _webController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (url) {
          setState(() {
            _isLoading = false;
          });
        },
      ));
  }

  Future<void> _generatePreview() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final user = context.read<AuthViewModel>().currentUser;
      final customer = context.read<DocumentViewModel>().getCustomerById(widget.document.customerId);

      if (user == null || customer == null) {
        throw Exception('Missing user or customer data');
      }

      final preview = await DocumentPreviewService.generatePreview(
        document: widget.document,
        customer: customer,
        user: user,
      );

      setState(() {
        _preview = preview;
        _isLoading = false;
      });

      // Load HTML content into web view
      if (_currentMode == PreviewMode.html) {
        _webController.loadHtmlString(preview.htmlContent);
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Preview - ${widget.document.formattedNumber}',
        actions: [
          IconButton(
            icon: Icon(_currentMode == PreviewMode.html ? Icons.picture_as_pdf : Icons.web),
            onPressed: _togglePreviewMode,
            tooltip: _currentMode == PreviewMode.html ? 'PDF View' : 'Web View',
          ),
          if (widget.showActions)
            PopupMenuButton<String>(
              onSelected: _handleMenuAction,
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'refresh',
                  child: Row(
                    children: [
                      Icon(Icons.refresh),
                      SizedBox(width: 8),
                      Text('Refresh'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'template',
                  child: Row(
                    children: [
                      Icon(Icons.palette),
                      SizedBox(width: 8),
                      Text('Change Template'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'fullscreen',
                  child: Row(
                    children: [
                      Icon(Icons.fullscreen),
                      SizedBox(width: 8),
                      Text('Fullscreen'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: widget.showActions && !_isLoading && _preview != null
          ? _buildFloatingActionButtons()
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Generating preview...',
              style: TextStyle(fontSize: 16, color: AppColors.textSecondaryColor),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.errorColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to generate preview',
              style: AppTextStyles.h4.copyWith(color: AppColors.errorColor),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondaryColor),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _generatePreview,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (_preview == null) {
      return const Center(child: Text('No preview available'));
    }

    return Column(
      children: [
        if (_currentMode == PreviewMode.pdf) _buildPDFModeHeader(),
        Expanded(
          child: _currentMode == PreviewMode.html
              ? _buildHTMLPreview()
              : _buildPDFPreview(),
        ),
      ],
    );
  }

  Widget _buildPDFModeHeader() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        border: Border(bottom: BorderSide(color: AppColors.borderColor)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Page $_currentPage of $_totalPages',
            style: AppTextStyles.bodyMedium,
          ),
          Row(
            children: [
              IconButton(
                onPressed: _currentPage > 1 ? _goToPreviousPage : null,
                icon: const Icon(Icons.navigate_before),
                tooltip: 'Previous Page',
              ),
              IconButton(
                onPressed: _currentPage < _totalPages ? _goToNextPage : null,
                icon: const Icon(Icons.navigate_next),
                tooltip: 'Next Page',
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _resetZoom,
                icon: const Icon(Icons.fit_screen),
                tooltip: 'Fit to Screen',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHTMLPreview() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderColor),
      ),
      child: InteractiveViewer(
        transformationController: _transformationController,
        minScale: 0.5,
        maxScale: 3.0,
        child: WebViewWidget(controller: _webController),
      ),
    );
  }

  Widget _buildPDFPreview() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderColor),
      ),
      child: PDFView(
        data: _preview!.pdfBytes,
        enableSwipe: true,
        swipeHorizontal: false,
        autoSpacing: true,
        pageSnap: true,
        onRender: (pages) {
          setState(() {
            _totalPages = pages ?? 0;
          });
        },
        onViewCreated: (PDFViewController controller) {
          _pdfController = controller;
        },
        onPageChanged: (page, total) {
          setState(() {
            _currentPage = page! + 1;
            _totalPages = total!;
          });
        },
        onError: (error) {
          setState(() {
            _error = error.toString();
          });
        },
      ),
    );
  }

  Widget _buildFloatingActionButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScaleTransition(
          scale: _fabAnimation,
          child: FloatingActionButton(
            heroTag: "share_fab",
            onPressed: _shareDocument,
            backgroundColor: AppColors.primaryColor,
            child: const Icon(Icons.share),
            tooltip: 'Share PDF',
          ),
        ),
        const SizedBox(height: 12),
        ScaleTransition(
          scale: _fabAnimation,
          child: FloatingActionButton(
            heroTag: "email_fab",
            onPressed: _emailDocument,
            backgroundColor: AppColors.infoColor,
            child: const Icon(Icons.email),
            tooltip: 'Send via Email',
          ),
        ),
        const SizedBox(height: 12),
        ScaleTransition(
          scale: _fabAnimation,
          child: FloatingActionButton(
            heroTag: "print_fab",
            onPressed: _printDocument,
            backgroundColor: AppColors.successColor,
            child: const Icon(Icons.print),
            tooltip: 'Print',
          ),
        ),
      ],
    );
  }

  // Navigation methods
  void _togglePreviewMode() {
    setState(() {
      _currentMode = _currentMode == PreviewMode.html 
          ? PreviewMode.pdf 
          : PreviewMode.html;
      _isLoading = true;
    });

    if (_currentMode == PreviewMode.html && _preview != null) {
      _webController.loadHtmlString(_preview!.htmlContent);
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _goToPreviousPage() {
    if (_pdfController != null && _currentPage > 1) {
      _pdfController!.setPage(_currentPage - 2);
    }
  }

  void _goToNextPage() {
    if (_pdfController != null && _currentPage < _totalPages) {
      _pdfController!.setPage(_currentPage);
    }
  }

  void _resetZoom() {
    if (_currentMode == PreviewMode.html) {
      _transformationController.value = Matrix4.identity();
    }
    // For PDF, we could implement zoom reset through the controller
  }

  // Action methods
  Future<void> _shareDocument() async {
    if (_preview == null) return;

    try {
      _showLoadingOverlay('Preparing to share...');

      final user = context.read<AuthViewModel>().currentUser!;
      final customer = context.read<DocumentViewModel>().getCustomerById(widget.document.customerId)!;

      await PDFService.shareDocument(
        document: widget.document,
        customer: customer,
        user: user,
      );

      _hideLoadingOverlay();
      
      NavigationUtils.showSnackBar(
        context,
        'Document shared successfully',
        type: SnackBarType.success,
      );
    } catch (e) {
      _hideLoadingOverlay();
      NavigationUtils.showSnackBar(
        context,
        'Failed to share document: $e',
        type: SnackBarType.error,
      );
    }
  }

  Future<void> _emailDocument() async {
    if (_preview == null) return;

    try {
      _showLoadingOverlay('Sending email...');

      final user = context.read<AuthViewModel>().currentUser!;
      final customer = context.read<DocumentViewModel>().getCustomerById(widget.document.customerId)!;

      if (customer.email.isEmpty) {
        _hideLoadingOverlay();
        NavigationUtils.showSnackBar(
          context,
          'Customer email address is not available',
          type: SnackBarType.warning,
        );
        return;
      }

      final result = await EmailService.sendDocumentByEmail(
        document: widget.document,
        customer: customer,
        user: user,
      );

      _hideLoadingOverlay();

      if (result.success) {
        NavigationUtils.showSnackBar(
          context,
          'Email sent successfully',
          type: SnackBarType.success,
        );
      } else {
        NavigationUtils.showSnackBar(
          context,
          result.error ?? 'Failed to send email',
          type: SnackBarType.error,
        );
      }
    } catch (e) {
      _hideLoadingOverlay();
      NavigationUtils.showSnackBar(
        context,
        'Failed to send email: $e',
        type: SnackBarType.error,
      );
    }
  }

  Future<void> _printDocument() async {
    if (_preview == null) return;

    try {
      _showLoadingOverlay('Preparing to print...');

      final user = context.read<AuthViewModel>().currentUser!;
      final customer = context.read<DocumentViewModel>().getCustomerById(widget.document.customerId)!;

      await PDFService.printDocument(
        document: widget.document,
        customer: customer,
        user: user,
      );

      _hideLoadingOverlay();
      
      NavigationUtils.showSnackBar(
        context,
        'Print dialog opened',
        type: SnackBarType.success,
      );
    } catch (e) {
      _hideLoadingOverlay();
      NavigationUtils.showSnackBar(
        context,
        'Failed to print document: $e',
        type: SnackBarType.error,
      );
    }
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'refresh':
        _generatePreview();
        break;
      case 'template':
        _showTemplateSelector();
        break;
      case 'fullscreen':
        _enterFullscreen();
        break;
    }
  }

  void _showTemplateSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildTemplateSelector(),
    );
  }

  Widget _buildTemplateSelector() {
    final templates = DocumentPreviewService.getAvailableTemplates();
    
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Choose Template',
                style: AppTextStyles.h3,
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...templates.map((template) => _buildTemplateOption(template)),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTemplateOption(PreviewTemplate template) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Color(int.parse(template.primaryColor.substring(1), radix: 16) + 0xFF000000),
            borderRadius: BorderRadius.circular(8),
          ),
          child: template.isDefault 
              ? const Icon(Icons.star, color: Colors.white, size: 20)
              : null,
        ),
        title: Text(
          template.name,
          style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          template.description,
          style: AppTextStyles.bodySmall,
        ),
        trailing: template.isDefault 
            ? const Chip(
                label: Text('Default', style: TextStyle(fontSize: 12)),
                backgroundColor: AppColors.primaryColor,
                labelStyle: TextStyle(color: Colors.white),
              )
            : null,
        onTap: () => _applyTemplate(template),
      ),
    );
  }

  Future<void> _applyTemplate(PreviewTemplate template) async {
    Navigator.pop(context);
    
    try {
      _showLoadingOverlay('Applying template...');

      final user = context.read<AuthViewModel>().currentUser!;
      final customer = context.read<DocumentViewModel>().getCustomerById(widget.document.customerId)!;

      final updatedPreview = await DocumentPreviewService.applyTemplate(
        document: widget.document,
        customer: customer,
        user: user,
        templateId: template.id,
      );

      setState(() {
        _preview = updatedPreview;
      });

      if (_currentMode == PreviewMode.html) {
        _webController.loadHtmlString(updatedPreview.htmlContent);
      }

      _hideLoadingOverlay();
      
      NavigationUtils.showSnackBar(
        context,
        'Template applied successfully',
        type: SnackBarType.success,
      );
    } catch (e) {
      _hideLoadingOverlay();
      NavigationUtils.showSnackBar(
        context,
        'Failed to apply template: $e',
        type: SnackBarType.error,
      );
    }
  }

  void _enterFullscreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _FullscreenPreview(
          preview: _preview!,
          document: widget.document,
          mode: _currentMode,
        ),
      ),
    );
  }

  // Loading overlay methods
  OverlayEntry? _overlayEntry;

  void _showLoadingOverlay(String message) {
    _overlayEntry = OverlayEntry(
      builder: (context) => LoadingOverlay(message: message),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _hideLoadingOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}

/// Preview mode enum
enum PreviewMode { html, pdf }

/// Fullscreen preview widget
class _FullscreenPreview extends StatefulWidget {
  final DocumentPreview preview;
  final Document document;
  final PreviewMode mode;

  const _FullscreenPreview({
    required this.preview,
    required this.document,
    required this.mode,
  });

  @override
  State<_FullscreenPreview> createState() => _FullscreenPreviewState();
}

class _FullscreenPreviewState extends State<_FullscreenPreview> {
  late WebViewController _webController;
  PDFViewController? _pdfController;
  PreviewMode _currentMode;

  @override
  void initState() {
    super.initState();
    _currentMode = widget.mode;
    _initializeWebController();
  }

  void _initializeWebController() {
    _webController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadHtmlString(widget.preview.htmlContent);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black.withOpacity(0.8),
        foregroundColor: Colors.white,
        title: Text('${widget.document.type} ${widget.document.formattedNumber}'),
        actions: [
          IconButton(
            icon: Icon(_currentMode == PreviewMode.html ? Icons.picture_as_pdf : Icons.web),
            onPressed: _toggleMode,
          ),
          IconButton(
            icon: const Icon(Icons.fullscreen_exit),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: _currentMode == PreviewMode.html
          ? WebViewWidget(controller: _webController)
          : PDFView(
              data: widget.preview.pdfBytes,
              enableSwipe: true,
              swipeHorizontal: false,
              autoSpacing: true,
              pageSnap: true,
              onViewCreated: (PDFViewController controller) {
                _pdfController = controller;
              },
            ),
    );
  }

  void _toggleMode() {
    setState(() {
      _currentMode = _currentMode == PreviewMode.html 
          ? PreviewMode.pdf 
          : PreviewMode.html;
    });
  }
}

/// Preview template model (if not already defined)
class PreviewTemplate {
  final String id;
  final String name;
  final String description;
  final String primaryColor;
  final bool isDefault;

  PreviewTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.primaryColor,
    required this.isDefault,
  });
}