import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/remote/network/api_manager.dart';
import '../../../model/category_model.dart';
import '../../../model/source_response/source.dart';
import 'articles_widget.dart';

class CategoryDetailsWidget extends StatelessWidget {
  final CategoryModel categoryModel;
  final bool isSearching;
  final String query;

  CategoryDetailsWidget(
      this.categoryModel,
      {this.isSearching = false,
        this.query = ""}
      );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: ApiManager.getSources(categoryModel.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text(snapshot.error.toString()));
        }
        if (snapshot.data!.status == "error") {
          return Center(child: Text(snapshot.data!.message!));
        }

        List<Source> sources = snapshot.data?.sources ?? [];

        return DefaultTabController(
          length: sources.length,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [

                if (!isSearching)
                  TabBar(
                    isScrollable: true,
                    tabs: sources
                        .map((source) => Tab(text: source.name))
                        .toList(),
                  ),

                const SizedBox(height: 16),
                Expanded(
                  child: TabBarView(
                    children: sources.map(
                            (source) => ArticlesWidget(
                                source: source,
                            isSearching: isSearching,
                            query: query,
                            ))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
