{-# LANGUAGE OverloadedStrings #-}

module Site.Personal.Header where

import Control.Lens
import Control.Monad.Reader
import Data.Env.Types
import Data.Foldable.Monoid
import Site.Common.Header
import Site.Common.Page
import Site.Personal.Page.About
-- import Site.Personal.Page.Characters
import Site.Personal.Page.Contact
-- import Site.Personal.Page.Favourites
-- import Site.Personal.Page.Health
import Site.Personal.Page.Intro
import Site.Personal.Page.Maths
import Site.Personal.Page.Music
import Site.Personal.Page.Origami
-- import Site.Personal.Page.Talks
import Site.Personal.Social
import Text.Blaze.Html5             as H hiding (main)

linkHamRadio ∷ (MonadReader Website m) ⇒ m Html
linkHamRadio = do
    urlHamRadio' <- view $ urls . urlHamRadio
    pure $ extNav (stringValue . show $ urlHamRadio') "Ham Radio"

linkSoftware ∷ (MonadReader Website m) ⇒ m Html
linkSoftware = do
    urlPortfolio' <- view $ urls . urlPortfolio
    pure $ extNav (stringValue . show $ urlPortfolio') "Website / App Portfolio"

linkBlogPersonal ∷ (MonadReader Website m) ⇒ m Html
linkBlogPersonal = do
    urlBlogPersonal' <- view $ urls . urlBlogPersonal
    pure $ extNav (stringValue . show $ urlBlogPersonal') "Blog"

linkReviews ∷ (MonadReader Website m) ⇒ m Html
linkReviews = do
    urlReviews' <- view $ urls . urlReviews
    pure $ extNav (stringValue . show $ urlReviews') "Reviews"

htmlHeader ∷ (MonadReader Website m) ⇒ m Html
htmlHeader = do
    socialIcons' <- socialIcons
    pages <- foldA [
        pageIntro,
        -- pageTalks,
        -- pageFavourites,
        -- pageCharacters,
        linkHamRadio,
        -- pageHealth,
        pageMusic,
        pageMaths,
        pageOrigami,
        pageAbout,
        linkSoftware,
        linkBlogPersonal,
        linkReviews,
        pageContact
        ]
    pure . makeHeader "#intro" "Ember Dart" socialIcons' $ pages
