module Page.Race.List exposing (view)

import App.Helpers exposing (formatDate)
import App.Msg
import Component.Icon as Icon
import Data.Race exposing (Race)
import Data.RaceResult exposing (RaceResult)
import Data.RaceType exposing (raceTypeReadable)
import DateFormat
import Html exposing (Html, a, div, h2, span, text)
import Html.Attributes exposing (attribute, class, href)
import Time


view : List Race -> List RaceResult -> Html App.Msg.Msg
view races results =
    div []
        [ div [ class "list-heading" ]
            [ h2 [ class "title is-2" ] [ text "Races" ]
            , a [ href "/races/add", class "button" ] [ Icon.plus, text "Add race" ]
            ]
        , div [ class "entries" ]
            (races
                |> List.sortBy (.date >> Time.posixToMillis)
                |> List.reverse
                |> List.map (raceRow results)
            )
        ]


raceRow : List RaceResult -> Race -> Html msg
raceRow results race =
    let
        count =
            List.length (List.filter (\result -> result.raceKey == race.key) results)

        date token =
            text (DateFormat.format [ token ] Time.utc race.date)
    in
    a [ class "entry", href ("/races/" ++ race.key) ]
        [ Html.time [ class "race-date", attribute "datetime" (formatDate race.date), attribute "aria-label" (formatDate race.date) ]
            [ span [] [ date DateFormat.dayOfMonthFixed ]
            , date DateFormat.monthNameAbbreviated
            ]
        , span [ class "entry-name" ]
            [ text race.name
            , span [ class "entry-meta" ] [ text (raceTypeReadable race.raceType) ]
            ]
        , span [ class "entry-value" ]
            [ text (String.fromInt count)
            , span [ class "unit" ]
                [ text
                    (if count == 1 then
                        " rider"

                     else
                        " riders"
                    )
                ]
            ]
        , Icon.chevron
        ]
