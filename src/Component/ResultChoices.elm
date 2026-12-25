module Component.ResultChoices exposing (category, outfit)

import Data.Outfit as Outfit exposing (Outfit)
import Data.ResultCategory exposing (ResultCategory(..), categoryToString)
import Html exposing (Html, div, input, label, span, text)
import Html.Attributes exposing (attribute, checked, class, for, id, name, type_, value)
import Html.Events exposing (onCheck)


category : ResultCategory -> (ResultCategory -> msg) -> Html msg
category current change =
    let
        row =
            choices "resultCategory" categoryToString current change
    in
    field "Category"
        [ row "" [ ( Amateurs, "Amateurs" ), ( Elite, "Elite" ), ( Other, "Other" ) ]
        , row "Klasse" [ ( Klasse1, "1" ), ( Klasse2, "2" ), ( Klasse3, "3" ), ( Klasse4, "4" ), ( Klasse5, "5" ) ]
        , row "Categorie" [ ( CatA, "A" ), ( CatB, "B" ), ( CatC, "C" ), ( CatD, "D" ) ]
        ]


outfit : Outfit -> (Outfit -> msg) -> Html msg
outfit current change =
    field "Outfit"
        [ choices "outfit"
            Outfit.outfitToString
            current
            change
            ""
            [ ( Outfit.WTOS, "WTOS" ), ( Outfit.WASP, "WASP" ), ( Outfit.Other, "Other" ) ]
        ]


field : String -> List (Html msg) -> Html msg
field title rows =
    div [ class "field is-horizontal", attribute "role" "radiogroup", attribute "aria-label" title ]
        [ div [ class "field-label" ] [ span [ class "label" ] [ text title ] ]
        , div [ class "field-body" ] [ div [ class "field result-choices" ] rows ]
        ]


choices : String -> (a -> String) -> a -> (a -> msg) -> String -> List ( a, String ) -> Html msg
choices group encode current change heading options =
    let
        choice ( option, caption ) =
            let
                key =
                    group ++ "-" ++ encode option
            in
            div [ class "result-choice" ]
                [ input
                    [ type_ "radio"
                    , name group
                    , id key
                    , value (encode option)
                    , checked (current == option)
                    , attribute "aria-label" (String.trim (heading ++ " " ++ caption))
                    , onCheck (always (change option))
                    ]
                    []
                , label [ for key ] [ text caption ]
                ]
    in
    div []
        [ if String.isEmpty heading then
            text ""

          else
            div [ class "choice-heading" ] [ text heading ]
        , div [ class "choice-row" ] (List.map choice options)
        ]
