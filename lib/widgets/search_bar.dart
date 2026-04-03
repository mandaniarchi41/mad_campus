import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/location_model.dart';

class CustomSearchBar extends StatelessWidget {
  final Function(LocationModel) onSelected;
  
  const CustomSearchBar({Key? key, required this.onSelected}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.8),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.5), width: 1),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 5))
            ]
          ),
          child: Autocomplete<LocationModel>(
            optionsBuilder: (TextEditingValue t) {
              if (t.text.isEmpty) return CampusData.locations;
              return CampusData.locations.where((l) => l.name.toLowerCase().contains(t.text.toLowerCase()));
            },
            displayStringForOption: (o) => o.name,
            onSelected: (loc) {
              FocusScope.of(context).unfocus();
              onSelected(loc);
            },
            fieldViewBuilder: (context, c, f, s) {
              return TextField(
                controller: c,
                focusNode: f,
                style: const TextStyle(fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: 'Search campus locations...',
                  prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF673AB7)),
                  suffixIcon: c.text.isNotEmpty ? IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 20),
                    onPressed: () { c.clear(); FocusScope.of(context).unfocus(); }
                  ) : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
              );
            },
            optionsViewBuilder: (context, onSelected, options) {
              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    width: MediaQuery.of(context).size.width - 40,
                    margin: const EdgeInsets.only(top: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)]
                    ),
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: options.length,
                      separatorBuilder: (c, i) => const Divider(height: 1),
                      itemBuilder: (c, i) {
                        final loc = options.elementAt(i);
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFF673AB7).withOpacity(0.1),
                            child: const Icon(Icons.location_on_rounded, color: Color(0xFF673AB7), size: 18)
                          ),
                          title: Text(loc.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(loc.description),
                          onTap: () => onSelected(loc),
                        );
                      }
                    )
                  )
                )
              );
            }
          ),
        ),
      ),
    );
  }
}
