module Component.Icon exposing (pencil, trophy)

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
