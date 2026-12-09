{-# LANGUAGE OverloadedStrings #-}

module Site.HamRadio.Header where

import Control.Lens
import Control.Monad.Reader
import Data.Env.Types
import Site.Common.Header
import Site.Common.Page
import Site.HamRadio.Page.Contact
import Site.HamRadio.Page.HamRadio
import Text.Blaze.Html5         as H hiding (main)

htmlHeader ∷ MonadReader Website m ⇒ m Html
htmlHeader = do
    urlPersonal' <- view $ urls . urlPersonal
    pageHamRadio' <- pageHamRadio
    pageContact' <- pageContact
    urlBlogHamRadio' <- view $ urls . urlBlogHamRadio
    pure . makeHeader "" "M0ORI: Ember Dart" mempty $ do
        extNav (stringValue $ show urlPersonal') "Ember Dart"
        pageHamRadio'
        extNav (stringValue $ show urlBlogHamRadio') "Blog"
        pageContact'
