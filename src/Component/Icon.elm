module Component.Icon exposing (calendar, chevron, more, pencil, people, plus, theme, trophy)

import Html exposing (Html)
import Html.Attributes exposing (attribute)
import Svg exposing (path, svg)
import Svg.Attributes exposing (d, fill, height, stroke, strokeLinecap, strokeLinejoin, strokeWidth, viewBox, width)


pencil : Html msg
pencil =
    icon "M4 16 17 3 21 7 8 20 3 21Z M14 6 18 10"


trophy : Html msg
trophy =
    icon "M6 3H18V8C18 17 6 17 6 8Z M6 5H2Q2 11 7 11 M18 5H22Q22 11 17 11 M12 15V20 M7 21H17"


icon : String -> Html msg
icon outline =
    svg
        [ viewBox "0 0 24 24"
        , width "1em"
        , height "1em"
        , fill "none"
        , stroke "currentColor"
        , strokeWidth "2"
        , strokeLinecap "round"
        , strokeLinejoin "round"
        , attribute "aria-hidden" "true"
        ]
        [ path [ d outline ] [] ]


calendar : Html msg
calendar =
    icon "M4 5H20V21H4Z M8 3V7 M16 3V7 M4 10H20 M8 14H10 M14 14H16 M8 17H10"


people : Html msg
people =
    icon "M12 8a4 4 0 1 1-8 0 4 4 0 1 1 8 0 M2 20v-1a6 5 0 0 1 12 0v1 M16 5a3 3 0 0 1 0 6 M17 14q5 1 5 6"


chevron : Html msg
chevron =
    icon "M9 5L16 12 9 19"


plus : Html msg
plus =
    icon "M5 12H19 M12 5V19"


more : Html msg
more =
    icon "M5 12h.5 M12 12h.5 M19 12h.5"


theme : Html msg
theme =
    icon "M12 3a9 9 0 1 0 0 18a9 9 0 1 0 0-18Z M12 3V21 M15 4V20 M18 6V18"
