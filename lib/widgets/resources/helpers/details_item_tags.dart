import 'package:kubenav/utils/constants.dart';
import 'package:kubenav/utils/helpers.dart';
import 'package:kubenav/utils/themes.dart';
import 'package:material_ui/material_ui.dart';

/// [_getLinkColor] returns the color for links within the details. The primary
/// color doesn't have enough contrast for small texts, so that we mix it with
/// the color of the text.
Color _getLinkColor(BuildContext context) {
  return Color.lerp(
    Theme.of(context).colorScheme.primary,
    Theme.of(context).extension<CustomColors>()!.textPrimary,
    0.4,
  )!;
}

/// The [DetailsItemTags] widget renders a list of [tags] (e.g. labels or
/// annotations) next to each other. If there are more than [maxTags] tags, the
/// remaining ones are hidden until the user expands the list, so that a long
/// list doesn't hide the other details of a resource.
class DetailsItemTags extends StatefulWidget {
  const DetailsItemTags({super.key, required this.tags, this.maxTags = 3});

  final List<Widget> tags;
  final int maxTags;

  @override
  State<DetailsItemTags> createState() => _DetailsItemTagsState();
}

class _DetailsItemTagsState extends State<DetailsItemTags> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final hidden = widget.tags.length - widget.maxTags;

    return Wrap(
      spacing: Constants.spacingSmall,
      runSpacing: Constants.spacingSmall,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ...(_isExpanded ? widget.tags : widget.tags.take(widget.maxTags)),
        if (hidden > 0)
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            borderRadius: BorderRadius.circular(Constants.spacingExtraSmall),
            child: Padding(
              padding: const EdgeInsets.all(Constants.spacingExtraSmall),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _isExpanded ? 'Show less' : '+$hidden',
                    semanticsLabel: _isExpanded ? null : 'Show $hidden more',
                    style: secondaryTextStyle(
                      context,
                      color: _getLinkColor(context),
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 20,
                    color: _getLinkColor(context),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// The [DetailsItemTag] widget renders a single [text] with a background. If the
/// text is too long it is cut, the complete text should then be shown via the
/// [onTap] function.
class DetailsItemTag extends StatelessWidget {
  const DetailsItemTag({
    super.key,
    required this.text,
    this.onTap,
    this.trailing,
  });

  final String text;
  final void Function()? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<CustomColors>()!;
    final borderRadius = BorderRadius.circular(Constants.spacingExtraSmall);

    return Material(
      color: customColors.textSecondary.withValues(alpha: Constants.opacityTag),
      borderRadius: borderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Constants.spacingSmall,
            vertical: Constants.spacingExtraSmall,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Constants.spacingSmall,
            children: [
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: secondaryTextStyle(
                    context,
                    color: customColors.textPrimary,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// The [DetailsItemHiddenTag] widget renders a [name] and a [value] as tag. The
/// value can contain sensitive data, so that it is only shown when the user
/// clicks on the tag.
class DetailsItemHiddenTag extends StatefulWidget {
  const DetailsItemHiddenTag({
    super.key,
    required this.name,
    required this.value,
  });

  final String name;
  final String value;

  @override
  State<DetailsItemHiddenTag> createState() => _DetailsItemHiddenTagState();
}

class _DetailsItemHiddenTagState extends State<DetailsItemHiddenTag> {
  bool _isVisible = false;

  @override
  Widget build(BuildContext context) {
    return DetailsItemTag(
      text: '${widget.name} = ${_isVisible ? widget.value : '••••••••'}',
      onTap: () {
        setState(() {
          _isVisible = !_isVisible;
        });
      },
      trailing: Icon(
        _isVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        semanticLabel: _isVisible ? 'Hide value' : 'Show value',
        size: 16,
        color: _getLinkColor(context),
      ),
    );
  }
}

/// The [DetailsItemLink] widget renders a [text], which can be used to go to
/// another resource or to run an action.
class DetailsItemLink extends StatelessWidget {
  const DetailsItemLink({super.key, required this.text, required this.onTap});

  final String text;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Constants.spacingExtraSmall),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: Constants.spacingExtraSmall,
        ),
        child: Text(
          text,
          style: secondaryTextStyle(context, color: _getLinkColor(context)),
        ),
      ),
    );
  }
}
