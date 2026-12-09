{-# LANGUAGE OverloadedStrings #-}

module Site.BlogTech.Header where

import Control.Lens
import Control.Monad.Reader
import Data.Env.Types
import Data.String
import Site.BlogTech.Page.Blog
import Site.Common.Header
import Site.Common.Page
import Text.Blaze.Html5           as H hiding (main)
import Text.Pandoc.Highlighting

htmlHeader ∷ MonadReader Website m ⇒ Html → Html → Html → m Html
htmlHeader blogPostLinks blogTagLinks blogPosts = do
    urlPortfolio' <- view $ urls . urlPortfolio
    pageBlog' <- pageBlog blogPostLinks blogTagLinks blogPosts
    atomXml' <- view $ siteType . atomUrl . to show
    pure . makeHeader "/#blog" "Blog" mempty $ do
        extNav (stringValue $ show urlPortfolio') "Website / App Portfolio"
        pageBlog'
        dlNav (toValue atomXml') "Atom Feed"
        H.style . fromString $ styleToCss haddock
