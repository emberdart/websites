{-# LANGUAGE OverloadedStrings #-}

module Site.BlogPersonal.Index where

-- import Control.Lens
import Control.Monad.Reader
import Data.Env.Types              as Env
import Site.BlogPersonal.Header
-- import Site.Common.Blog.Feed
import Site.Common.Error.NotFound
import Site.Common.Head
import Text.Blaze.Html5            as H hiding (main)
import Text.Blaze.Html5.Attributes as A

page ∷ MonadReader Website m ⇒ Html → Html → Html → m Html
page blogPostLinks blogTagLinks blogPosts = do
    -- title' <- view Env.title
    header' <- htmlHeader blogPostLinks blogTagLinks blogPosts
    head' <- htmlHead
    pure . (docTypeHtml ! lang "en-GB") $ do
        head'
        header'

page404 ∷ MonadReader Website m ⇒ m Html
page404 = defaultPage404
