module Page.Result.Edit.View exposing (view)

import Component.Icon
import Component.ResultChoices as ResultChoices
import Component.SubmitButton
import Component.TextInput
import Data.ResultCategory exposing (categoryReadable)
import Html exposing (Html, div, h2, label, p, text)
import Html.Attributes exposing (class)
import Page.Result.Edit.Model exposing (Model)
import Page.Result.Edit.Msg as Msg exposing (Msg)


view : Model -> Html Msg
view resultEdit =
    let
        submitDisabled =
            String.isEmpty resultEdit.result

        -- Check if result exists
    in
    div []
        [ h2 [ class "title is-2" ] [ text "Edit result" ]
        , Component.TextInput.view
            { id = "result"
            , label = "Result"
            , value = resultEdit.result
            , onInput = Msg.Result
            , autofocus = True
            , icon = Just Component.Icon.trophy
            , isHorizontal = True
            }
        , div [ class "field is-horizontal" ]
            [ div [ class "field-label" ]
                [ label [ class "label" ] [ text "Current category" ]
                ]
            , div [ class "field-body" ]
                [ div [ class "field" ]
                    [ p [ class "control" ] [ text <| categoryReadable resultEdit.currentCategory ]
                    ]
                ]
            ]
        , ResultChoices.category resultEdit.category Msg.Category
        , div [ class "field is-horizontal" ]
            [ div [ class "field-label" ] []
            , div [ class "field-body" ]
                [ div [ class "field" ]
                    [ p [ class "control" ]
                        [ Component.SubmitButton.view
                            { text = "Edit result"
                            , onClick = Msg.Submit
                            , isDisabled = submitDisabled
                            , name = Just "action"
                            }
                        ]
                    ]
                ]
            ]
        ]
