import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:anim_search/models/anime_model.dart';
import 'package:anim_search/providers/data_provider.dart';
import 'package:anim_search/widgets/anime_details_genres.dart';
import 'package:anim_search/widgets/anime_details_header.dart';
import 'package:anim_search/widgets/recommendation_card.dart';
import 'package:anim_search/widgets/web_view_container.dart';

class AnimeDetailScreen extends StatefulWidget {
  static const routeName = '/animedetailscreen';

  @override
  _AnimeDetailScreenState createState() => _AnimeDetailScreenState();
}

class _AnimeDetailScreenState extends State<AnimeDetailScreen> {
  bool _isInit = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_isInit) {
      final animeId = ModalRoute.of(context)!.settings.arguments as int;

      Provider.of<DataProvider>(context, listen: false)
          .getAnimeData(animeId);

      _isInit = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);
    final AnimeModel animeData = dataProvider.animeData;

    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.orange,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: !dataProvider.isLoading
          ? FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  WebViewContainer(animeData.url),
            ),
          );
        },
        child: const Icon(Icons.open_in_browser_outlined,
            color: Colors.white),
      )
          : null,
      body: dataProvider.isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 5,
        ),
      )
          : Stack(
        children: [
          Container(
            height: screenWidth / 1.3,
            width: screenWidth,
            color: Colors.orange,
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.3),
                BlendMode.multiply,
              ),
              child: Hero(
                tag: animeData.malId,
                child: Image.network(
                  animeData.imageUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: EdgeInsets.only(top: screenWidth / 1.5),
            child: Container(
              width: screenWidth,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25)
                        .copyWith(top: 25),
                    child: AnimeDetailsHeader(animeData: animeData),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25)
                        .copyWith(top: 25),
                    child: Text(
                      animeData.synopsis,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 25, vertical: 15),
                    child:
                    AnimeDetailsGenres(animeData: animeData),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 25),
                    child: Text(
                      'Animes Like This',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    height: screenWidth / 2,
                    margin: const EdgeInsets.symmetric(vertical: 15)
                        .copyWith(bottom: 35),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount:
                      dataProvider.recommendationList.length,
                      itemBuilder: (context, index) {
                        return RecommendationCard(
                          recData: dataProvider
                              .recommendationList[index],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
