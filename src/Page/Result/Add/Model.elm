module Page.Result.Add.Model exposing (Model, initial, isEligible)

import Data.Outfit as Outfit exposing (Outfit)
import Data.RaceResult exposing (RaceResult)
import Data.ResultCategory as ResultCategory exposing (ResultCategory)
import Data.Rider exposing (Rider)


type alias Model =
    { raceKey : String
    , riderKey : Maybe String
    , result : String
    , category : ResultCategory
    , outfit : Outfit
    , strava : String
    }


initial : Model
initial =
    { raceKey = ""
    , riderKey = Nothing
    , result = ""
    , category = ResultCategory.Amateurs
    , outfit = Outfit.WTOS
    , strava = ""
    }


isEligible : String -> List RaceResult -> Rider -> Bool
isEligible raceKey results rider =
    not (List.any (\result -> result.raceKey == raceKey && result.riderKey == rider.key) results)
