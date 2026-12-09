{-# LANGUAGE OverloadedStrings #-}

module Site.Portfolio.Index where

import Control.Monad.Reader
import Data.Env.Types              as Env
import Site.Common.Error.NotFound
import Site.Common.GitHub
import Site.Common.Head
import Site.Portfolio.Header
import Text.Blaze.Html5            as H hiding (main)
import Text.Blaze.Html5.Attributes as A

page ∷ (MonadReader [Repo] n, MonadReader Website m) ⇒ n (m Html)
page = do
    header' <- htmlHeader
    pure $ do
        head' <- htmlHead
        header'' <- header'
        pure . (docTypeHtml ! lang "en-GB") $ do
            head'
            header''

page404 ∷ MonadReader Website m ⇒ m Html
page404 = defaultPage404
