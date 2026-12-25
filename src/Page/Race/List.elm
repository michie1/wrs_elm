module Page.Race.List exposing (view)

import App.Helpers exposing (formatDate)
import App.Msg
import Data.Race exposing (Race)
import Data.RaceResult exposing (RaceResult)
import Data.RaceType exposing (raceTypeReadable)
import Html exposing (Html, a, div, h2, table, tbody, td, text, th, thead, tr)
import Html.Attributes exposing (class, href, style)
import Time exposing (posixToMillis)


view : List Race -> List RaceResult -> Html App.Msg.Msg
view races results =
    div []
        [ h2 [ class "title is-2" ] [ text "Races" ]
        , addButton
        , raceTable races results
        ]


addButton : Html App.Msg.Msg
addButton =
    a [ href "/races/add", class "button" ] [ text "Add race" ]


raceTable : List Race -> List RaceResult -> Html App.Msg.Msg
raceTable unsortedRaces results =
    let
        races =
            unsortedRaces
                |> List.sortWith
                    (\a b ->
                        if posixToMillis a.date < posixToMillis b.date then
                            LT

                        else if posixToMillis a.date > posixToMillis b.date then
                            GT

                        else
                            EQ
                    )
                |> List.reverse
    in
    div [ class "table-container" ]
        [ table [ class "table races" ]
            [ thead []
                [ tr []
                    [ th [] [ text "Name" ]
                    , th [] [ text "Date" ]
                    , th [] [ text "Category" ]
                    , th [] [ text "Riders" ]
                    ]
                ]
            , tbody []
                (List.map
                    (\race ->
                        let
                            participants =
                                countParticipants race.key results

                            dateString =
                                formatDate race.date
                        in
                        tr []
                            [ td []
                                [ a
                                    [ href ("/races/" ++ race.key), style "display" "block" ]
                                    [ text race.name ]
                                ]
                            , td [] [ text <| dateString ]
                            , td [] [ text <| raceTypeReadable race.raceType ]
                            , td
                                [ Html.Attributes.attribute "data-unit"
                                    (if participants == 1 then
                                        "rider"

                                     else
                                        "riders"
                                    )
                                ]
                                [ text <| String.fromInt participants ]
                            ]
                    )
                    races
                )
            ]
        ]


countParticipants : String -> List RaceResult -> Int
countParticipants raceKey results =
    List.length
        (List.filter
            (\result -> result.raceKey == raceKey)
            results
        )
