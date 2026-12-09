{-# LANGUAGE OverloadedStrings #-}

module Site.Portfolio.Page.FreeSoftware where

import Control.Monad.Reader
import Data.Env.Types
import Data.Foldable
import Data.NonEmpty               qualified as NE
import Site.Common.Bootstrap
import Site.Common.Card
import Site.Common.GitHub
import Site.Common.Page
import Text.Blaze.Html5            as H hiding (main)
import Text.Blaze.Html5.Attributes as A

pageFs ∷ (MonadReader [Repo] n, MonadReader Website m) ⇒ n (m Html)
pageFs = do
    repos <- ask
    pure . plainBreadcrumb (NE.trustedNonEmpty "Free Software") . makePage "fs" "Free Software" customLayout notDefaultPage $ do
        row . (H.div ! class_ "col-md-12 text-center") $ p "Some of the free software projects Ember Dart has created or contributed to are:"
        traverse_ renderCard repos
