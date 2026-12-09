{-# LANGUAGE OverloadedStrings #-}

module Site.BlogPersonal.Header where

import Control.Lens
import Control.Monad.Reader
import Data.Env.Types
import Data.String
import Site.BlogPersonal.Page.Blog
import Site.Common.Header
import Site.Common.Page
import Text.Blaze.Html5         as H hiding (main)
import Text.Pandoc.Highlighting

htmlHeader ∷ MonadReader Website m ⇒ Html → Html → Html → m Html
htmlHeader blogPostLinks blogTagLinks blogPosts = do
    urlPersonal' <- view $ urls . urlPersonal
    pageBlog' <- pageBlog blogPostLinks blogTagLinks blogPosts
    atomXml' <- view $ siteType . atomUrl . to show
    pure . makeHeader "/#blog" "Ember Dart's Blog" mempty $ do
        extNav (stringValue $ show urlPersonal') "Ember Dart"
        pageBlog'
        dlNav (toValue atomXml') "Atom Feed"
        H.style . fromString $ styleToCss haddock
