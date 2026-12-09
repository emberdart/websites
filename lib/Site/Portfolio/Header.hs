{-# LANGUAGE OverloadedStrings #-}

module Site.Portfolio.Header where

import Control.Lens
import Control.Monad.Reader
import Data.Env.Types
import Site.Common.GitHub
import Site.Common.Header
import Site.Common.Page
import Site.Portfolio.Page.Contact
import Site.Portfolio.Page.FreeSoftware
import Site.Portfolio.Page.Portfolio
import Text.Blaze.Html5               as H hiding (main)

linkBlogTech ∷ (MonadReader Website m) ⇒ m Html
linkBlogTech = do
    urlBlogTech' <- view $ urls . urlBlogTech
    pure $ extNav (stringValue $ show urlBlogTech') "Blog"

-- Todo Technologies, Pricing, Blog, About
htmlHeader ∷ (MonadReader [Repo] n, MonadReader Website m) ⇒ n (m Html)
htmlHeader = do
    pageFs' <- pageFs
    pure $ do
        pagePortfolio' <- pagePortfolio
        pageContact' <- pageContact
        pageFs'' <- pageFs'
        linkBlogTech' <- linkBlogTech
        pure . makeHeader "" "" mempty $ do
            pagePortfolio'
            pageFs''
            linkBlogTech'
            pageContact'
