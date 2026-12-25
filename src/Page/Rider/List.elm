module Page.Rider.List exposing (view)

import App.Msg
import Component.Icon as Icon
import Data.Licence exposing (licenceLabel)
import Data.Race exposing (Race)
import Data.RaceResult exposing (RaceResult)
import Data.Rider exposing (Rider, getPointsByRiderId)
import Html exposing (Html, a, div, h2, span, text)
import Html.Attributes exposing (attribute, class, href)


view : List Rider -> List Race -> List RaceResult -> Html App.Msg.Msg
view riders races results =
    let
        standings =
            riders
                |> List.map (\rider -> ( rider, getPointsByRiderId rider.key results races ))
                |> List.sortBy Tuple.second
                |> List.reverse

        -- Equal scores share a place. The next place counts all riders above it.
        addRow ( rider, points ) ( previous, rows ) =
            let
                position =
                    previous.position + 1

                rank =
                    if previous.points == Just points then
                        previous.rank

                    else
                        position
            in
            ( { position = position, rank = rank, points = Just points }
            , riderRow rank rider points :: rows
            )
    in
    div []
        [ div [ class "list-heading" ]
            [ h2 [ class "title is-2" ] [ text "Riders" ]
            , a [ href "/riders/add", class "button" ] [ Icon.plus, text "Add rider" ]
            ]
        , div [ class "entries" ]
            (standings
                |> List.foldl addRow ( { position = 0, rank = 0, points = Nothing }, [] )
                |> Tuple.second
                |> List.reverse
            )
        ]


riderRow : Int -> Rider -> Int -> Html msg
riderRow rank rider points =
    a [ class "entry", href ("/riders/" ++ rider.key) ]
        [ span
            [ class "rank"
            , attribute "data-rank"
                (if points > 0 then
                    String.fromInt rank

                 else
                    ""
                )
            ]
            [ text (String.fromInt rank) ]
        , span [ class "entry-name" ]
            [ text rider.name
            , span [ class "entry-meta" ] [ text (licenceLabel rider.licence) ]
            ]
        , span [ class "entry-value" ] [ text (String.fromInt points), span [ class "unit" ] [ text " pts" ] ]
        , Icon.chevron
        ]
