import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../../../common/constants.dart';
import '../../../common/config.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/my_recipes/my_recipes_bloc.dart';
import '../../../blocs/my_recipes/my_recipes_events.dart';
import '../../../blocs/my_recipes/my_recipes_state.dart';
import '../../../domain/models/recipe.dart';
import '../../../l10n/app_localizations.dart';
import '../../widgets/outlined_field.dart';

class AddEditRecipePage extends StatefulWidget {
  final Recipe? recipe; // null = add mode, non-null = edit mode

  const AddEditRecipePage({Key? key, this.recipe}) : super(key: key);

  @override
  State<AddEditRecipePage> createState() => _AddEditRecipePageState();
}

class _AddEditRecipePageState extends State<AddEditRecipePage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _imageUrlController;
  late TextEditingController _servingsController;
  late TextEditingController _prepTimeController;
  late TextEditingController _cookTimeController;
  late TextEditingController _caloriesController;

  final List<TextEditingController> _ingredientControllers = [];
  final List<TextEditingController> _instructionControllers = [];
  final List<String> _tags = [];
  final TextEditingController _tagController = TextEditingController();

  bool _isUploadingImage = false;
  bool _hasChanges = false;

  bool get isEditMode => widget.recipe != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.recipe?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.recipe?.description ?? '',
    );
    _imageUrlController = TextEditingController(
      text: widget.recipe?.imageUrl ?? '',
    );
    _servingsController = TextEditingController(
      text: widget.recipe != null
          ? widget.recipe!.servingsCount.toString()
          : '4',
    );

    // Parse time
    _prepTimeController = TextEditingController(
      text: widget.recipe?.prepTime.toString() ?? '15',
    );
    _cookTimeController = TextEditingController(
      text: widget.recipe?.cookTime.toString() ?? '30',
    );

    _caloriesController = TextEditingController(
      text: widget.recipe != null ? widget.recipe!.calories.toString() : '500',
    );

    // Load existing ingredients and instructions
    if (widget.recipe != null) {
      for (var ingredient in widget.recipe!.ingredients) {
        _ingredientControllers.add(TextEditingController(text: ingredient));
      }
      for (var instruction in widget.recipe!.instructions) {
        _instructionControllers.add(TextEditingController(text: instruction));
      }
      _tags.addAll(widget.recipe!.tags);
    } else {
      // Start with one ingredient and instruction field
      _ingredientControllers.add(TextEditingController());
      _instructionControllers.add(TextEditingController());
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    _servingsController.dispose();
    _prepTimeController.dispose();
    _cookTimeController.dispose();
    _caloriesController.dispose();
    _tagController.dispose();
    for (var controller in _ingredientControllers) {
      controller.dispose();
    }
    for (var controller in _instructionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _markChanged() {
    if (!_hasChanges) setState(() => _hasChanges = true);
  }

  void _say(String message) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(message)));

  void _addIngredientField() {
    setState(() {
      _ingredientControllers.add(TextEditingController());
    });
  }

  void _removeIngredientField(int index) {
    setState(() {
      _ingredientControllers[index].dispose();
      _ingredientControllers.removeAt(index);
    });
  }

  void _addInstructionField() {
    setState(() {
      _instructionControllers.add(TextEditingController());
    });
  }

  void _removeInstructionField(int index) {
    setState(() {
      _instructionControllers[index].dispose();
      _instructionControllers.removeAt(index);
    });
  }

  void _addTag() {
    final tag = _tagController.text.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
    }
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
  }

  Future<void> _pickAndUploadImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (picked == null) {
        return;
      }

      setState(() {
        _isUploadingImage = true;
      });

      final bytes = await picked.readAsBytes();

      final b64 = base64Encode(bytes);

      if (!mounted) return;
      final authState = context.read<AuthCubit>().state;
      final accessToken = authState.accessToken;
      if (accessToken == null) {
        throw Exception('Not authenticated');
      }

      final String baseUrl = AppConfig.baseUrl; // Use centralized config

      final resp = await http.post(
        Uri.parse('$baseUrl/api/recipes/upload-image'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode({'image_base64': b64}),
      );

      if (resp.statusCode != 200) {
        throw Exception('Upload failed: ${resp.body}');
      }

      final data = jsonDecode(resp.body);
      final imageUrl = data['image_url'];

      if (!mounted) return;
      setState(() {
        _imageUrlController.text = imageUrl;
        _isUploadingImage = false;
        _hasChanges = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isUploadingImage = false);
      _say(AppLocalizations.of(context)!.photoUploadFailed);
    }
  }

  void _saveRecipe() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Collect ingredients and instructions
    final ingredients = _ingredientControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    final instructions = _instructionControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    if (ingredients.isEmpty) {
      _say(AppLocalizations.of(context)!.ingredientRequired);
      return;
    }

    if (instructions.isEmpty) {
      _say(AppLocalizations.of(context)!.stepRequired);
      return;
    }

    final imageUrl = _imageUrlController.text.trim().isEmpty
        ? null
        : _imageUrlController.text.trim();

    final event = isEditMode
        ? UpdateRecipeEvent(
            recipeId: widget.recipe!.id,
            name: _nameController.text.trim(),
            description: _descriptionController.text.trim(),
            imageUrl: imageUrl,
            servingsCount: int.tryParse(_servingsController.text) ?? 4,
            prepTime: int.tryParse(_prepTimeController.text) ?? 0,
            cookTime: int.tryParse(_cookTimeController.text) ?? 0,
            calories: int.tryParse(_caloriesController.text) ?? 0,
            ingredients: ingredients,
            instructions: instructions,
            tags: _tags,
          )
        : AddRecipeEvent(
            name: _nameController.text.trim(),
            description: _descriptionController.text.trim(),
            imageUrl: imageUrl,
            servingsCount: int.tryParse(_servingsController.text) ?? 4,
            prepTime: int.tryParse(_prepTimeController.text) ?? 0,
            cookTime: int.tryParse(_cookTimeController.text) ?? 0,
            calories: int.tryParse(_caloriesController.text) ?? 0,
            ingredients: ingredients,
            instructions: instructions,
            tags: _tags,
          );

    context.read<MyRecipesBloc>().add(event);
  }

  void _onSaved(BuildContext context, MyRecipesState state) {
    final l10n = AppLocalizations.of(context)!;
    if (state.error != null) {
      _say(l10n.recipeActionFailed);
      return;
    }
    _say(isEditMode ? l10n.recipeUpdated : l10n.recipePublished);
    Navigator.pop(context, true);
  }

  Future<void> _confirmLeaving() async {
    final l10n = AppLocalizations.of(context)!;
    final isLeaving = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.discardChangesTitle),
        content: Text(l10n.discardChangesMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l10n.discard),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.keepEditing),
          ),
        ],
      ),
    );
    if (isLeaving == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String? wholeNumber(String? value) =>
        int.tryParse(value?.trim() ?? '') == null
        ? l10n.wholeNumberRequired
        : null;
    String? Function(String?) required(String message) =>
        (value) => (value?.trim() ?? '').isEmpty ? message : null;

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeaving();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditMode ? l10n.editRecipe : l10n.addRecipe),
          centerTitle: true,
        ),
        body: BlocConsumer<MyRecipesBloc, MyRecipesState>(
          listenWhen: (previous, current) =>
              (previous.isAdding || previous.isUpdating) &&
              !current.isAdding &&
              !current.isUpdating,
          listener: _onSaved,
          builder: (context, state) {
            final isSaving = state.isAdding || state.isUpdating;
            return Form(
              key: _formKey,
              onChanged: _markChanged,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    _SectionTitle(l10n.recipeBasics),
                    _field(
                      _nameController,
                      label: l10n.recipeName,
                      hint: l10n.recipeNameHint,
                      validator: required(l10n.recipeNameRequired),
                    ),
                    _field(
                      _descriptionController,
                      label: l10n.recipeDescription,
                      hint: l10n.recipeDescriptionHint,
                      maxLines: 3,
                      validator: required(l10n.recipeDescriptionRequired),
                    ),
                    _SectionTitle(l10n.recipePhotoOptional),
                    _photo(l10n),
                    _SectionTitle(l10n.recipeTimeAndServings),
                    _pair(
                      _field(
                        _prepTimeController,
                        label: l10n.prepMinutes,
                        isNumber: true,
                        validator: wholeNumber,
                      ),
                      _field(
                        _cookTimeController,
                        label: l10n.cookMinutes,
                        isNumber: true,
                        validator: wholeNumber,
                      ),
                    ),
                    _pair(
                      _field(
                        _servingsController,
                        label: l10n.servingsLabel,
                        isNumber: true,
                        validator: wholeNumber,
                      ),
                      _field(
                        _caloriesController,
                        label: l10n.caloriesLabel,
                        isNumber: true,
                        validator: wholeNumber,
                      ),
                    ),
                    _SectionTitle(l10n.ingredients),
                    for (final (index, controller)
                        in _ingredientControllers.indexed)
                      _removableRow(
                        _field(controller, hint: l10n.ingredientRowHint),
                        tooltip: l10n.removeIngredientRow(index + 1),
                        onRemove: _ingredientControllers.length > 1
                            ? () => _removeIngredientField(index)
                            : null,
                      ),
                    _addButton(l10n.addIngredientRow, _addIngredientField),
                    _SectionTitle(l10n.instructions),
                    for (final (index, controller)
                        in _instructionControllers.indexed)
                      _removableRow(
                        _field(
                          controller,
                          label: l10n.stepNumber(index + 1),
                          hint: l10n.stepHint,
                          maxLines: 2,
                        ),
                        tooltip: l10n.removeStep(index + 1),
                        onRemove: _instructionControllers.length > 1
                            ? () => _removeInstructionField(index)
                            : null,
                      ),
                    _addButton(l10n.addStep, _addInstructionField),
                    _SectionTitle(l10n.tagsOptional),
                    _removableRow(
                      _field(
                        _tagController,
                        hint: l10n.tagHint,
                        onSubmitted: (_) => _addTag(),
                      ),
                      tooltip: l10n.addTag,
                      icon: Icons.add_circle_outline,
                      onRemove: _addTag,
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tag in _tags)
                          InputChip(
                            label: Text(tag),
                            onDeleted: () => _removeTag(tag),
                          ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: isSaving ? null : _saveRecipe,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                      ),
                      child: isSaving
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              isEditMode
                                  ? l10n.saveChanges
                                  : l10n.publishRecipe,
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _photo(AppLocalizations l10n) {
    final hasPhoto = _imageUrlController.text.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (hasPhoto)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              _imageUrlController.text,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => ColoredBox(
                color: context.brandTint,
                child: Icon(
                  Icons.broken_image_outlined,
                  size: 48,
                  color: context.brandText,
                ),
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: _isUploadingImage ? null : _pickAndUploadImage,
          icon: _isUploadingImage
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.add_photo_alternate_outlined),
          label: Text(
            _isUploadingImage
                ? l10n.uploadingPhoto
                : hasPhoto
                ? l10n.changePhoto
                : l10n.choosePhoto,
          ),
        ),
        if (hasPhoto)
          TextButton.icon(
            onPressed: () => setState(() {
              _imageUrlController.clear();
              _hasChanges = true;
            }),
            icon: const Icon(Icons.delete_outline),
            label: Text(l10n.removePhoto),
          ),
      ],
    );
  }

  /// Side by side while the labels fit, stacked once the text is enlarged.
  Widget _pair(Widget first, Widget second) {
    if (MediaQuery.textScalerOf(context).scale(1) > 1.3) {
      return Column(spacing: 12, children: [first, second]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Expanded(child: first),
        Expanded(child: second),
      ],
    );
  }

  Widget _addButton(String label, VoidCallback onPressed) =>
      OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.add),
        label: Text(label),
      );

  Widget _removableRow(
    Widget field, {
    required String tooltip,
    required VoidCallback? onRemove,
    IconData icon = Icons.remove_circle_outline,
  }) => Row(
    children: [
      Expanded(child: field),
      if (onRemove != null)
        IconButton(
          tooltip: tooltip,
          onPressed: onRemove,
          color: context.brandText,
          icon: Icon(icon),
        ),
    ],
  );

  Widget _field(
    TextEditingController controller, {
    String? label,
    String? hint,
    int maxLines = 1,
    bool isNumber = false,
    String? Function(String?)? validator,
    ValueChanged<String>? onSubmitted,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : null,
      validator: validator,
      onFieldSubmitted: onSubmitted,
      decoration: outlinedField(context, label: label, hint: hint),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).textTheme.titleLarge?.color,
        ),
      ),
    ),
  );
}
