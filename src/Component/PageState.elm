module Component.PageState exposing (empty, list, loading)

import App.Page exposing (Page(..))
import Html exposing (Html, div, h2, h3, img, p, span, text)
import Html.Attributes exposing (alt, attribute, class, height, src, width)


empty : Html msg -> String -> String -> List (Html msg) -> Html msg
empty icon heading hint actions =
    div [ class "empty-state" ]
        ([ icon, h3 [] [ text heading ], p [] [ text hint ] ] ++ actions)


list : String -> Html msg -> Html msg -> String -> String -> List (Html msg) -> Html msg
list heading action icon message hint rows =
    div []
        [ div [ class "list-heading" ]
            [ h2 [ class "title is-2" ] [ text heading ]
            , if List.isEmpty rows then
                text ""

              else
                action
            ]
        , if List.isEmpty rows then
            empty icon message hint [ action ]

          else
            div [ class "entries" ] rows
        ]


loading : Page -> Html msg
loading page =
    let
        block size =
            span [ class ("placeholder " ++ size) ] []

        rows count =
            div [ class "entries" ]
                (List.repeat count
                    (div [ class "entry" ]
                        [ block "tile"
                        , div [ class "entry-name" ] [ block "line", block "caption" ]
                        , block "number"
                        ]
                    )
                )

        listing title =
            [ div [ class "list-heading" ] [ h2 [ class "title is-2" ] [ text title ], block "action" ], rows 5 ]

        details =
            [ block "heading", block "summary", rows 3 ]

        content =
            case page of
                Races ->
                    listing "Races"

                Riders ->
                    listing "Riders"

                RaceDetails _ ->
                    details

                RiderDetails _ ->
                    details

                _ ->
                    block "heading" :: List.repeat 4 (div [ class "field" ] [ block "caption", block "input-box" ])
    in
    div [ class "loading-page", attribute "role" "status" ]
        [ div [ class "skeleton", attribute "aria-hidden" "true" ] content
        , div [ class "loading-ride" ]
            [ img [ src "/static/cycling.svg", alt "", width 520, height 248 ] []
            , text "Loading results…"
            ]
        ]
