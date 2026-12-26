module App.Model exposing (App, initial, validateResultRider)

import App.Page exposing (Page)
import Browser.Navigation
import Data.Flags exposing (Flags)
import Data.Race exposing (Race)
import Data.RaceResult exposing (RaceResult)
import Data.Rider exposing (Rider)
import Data.User exposing (User)
import Page.Result.Add.Model as ResultAdd
import Time exposing (Posix)


type alias App =
    { navKey : Browser.Navigation.Key
    , page : Page
    , riders : Maybe (List Rider)
    , races : Maybe (List Race)
    , results : Maybe (List RaceResult)
    , token : Maybe String
    , user : Maybe User
    , wtosLoginUrl : String
    , lastRiderKey : Maybe String
    , now : Posix
    , mobileMenuOpen : Bool
    }


initial : Flags -> Browser.Navigation.Key -> App
initial flags navKey =
    App navKey App.Page.Races Nothing Nothing Nothing Nothing Nothing flags.wtosLoginUrl flags.lastRiderKey (Time.millisToPosix 0) False


validateResultRider : App -> App
validateResultRider app =
    case ( app.page, app.riders, app.results ) of
        ( App.Page.ResultAdd form, Just riders, Just results ) ->
            case form.riderKey of
                Just key ->
                    if List.any (\rider -> rider.key == key && ResultAdd.isEligible form.raceKey results rider) riders then
                        app

                    else
                        { app | page = App.Page.ResultAdd { form | riderKey = Nothing } }

                Nothing ->
                    app

        _ ->
            app
