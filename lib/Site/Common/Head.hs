{-# LANGUAGE OverloadedStrings #-}

module Site.Common.Head where

import Control.Lens
import Control.Monad               (when)
import Control.Monad.Reader
import Data.Env.Types              as Env
import Data.Foldable
import Data.NonEmpty               qualified as NE
import Site.Common.Blog.Feed
import Site.Common.Blog.Types      as BlogTypes
import Text.Blaze.Html5            as H hiding (main)
import Text.Blaze.Html5.Attributes as A

toOGProfileList ∷ OpenGraphProfile → [(AttributeValue, AttributeValue)]
toOGProfileList ogProfile = [
    ("profile:first_name", ogProfile ^. ogProfileFirstName . to NE.getNonEmpty . to textValue),
    ("profile:last_name", ogProfile ^. ogProfileLastName . to NE.getNonEmpty . to textValue),
    ("profile:username", ogProfile ^. ogProfileUsername . to NE.getNonEmpty . to textValue),
    ("profile:gender", ogProfile ^. ogProfileGender . to NE.getNonEmpty . to textValue)
    ]

toOGList ∷ OpenGraphInfo → [(AttributeValue, AttributeValue)]
toOGList OGWebsite = [
    ("og:type", "website")
    ]
toOGList (OGArticle ogArticle) = [
    ("og:type", "article"),
    ("article:published_time", ogArticle ^. ogArticlePublishedTime . to show . to stringValue),
    -- ("article:expiration_time", ...)
    -- ("article:author", -- ???
    ("article:section", ogArticle ^. ogArticleSection . to NE.getNonEmpty . to textValue)
    ]
        <> ogArticle ^. ogArticleTag . each . to (\t -> [("article:tag", textValue (NE.getNonEmpty (BlogTypes.getTag t)))])
        <> ogArticle ^. ogArticleAuthor . each . to toOGProfileList
    -- TODO: optional values
    --  ("article:modified_time", ogArticle ^. ogArticleModifiedTime . folded . to show . to stringValue),
toOGList (OGProfile ogProfile) = [
    ("og:type", "profile")
    ] <> ogProfile ^. to toOGProfileList

metas ∷ MonadReader Website m ⇒ m Html
metas = do
    title' <- view Env.title
    pageUrl' <- view pageUrl
    previewImgUrl' <- view previewImgUrl
    description' <- view description
    openGraphInfo' <- view openGraphInfo
    pure $ do
        meta ! charset "utf-8"
        traverse_ (\(aName, aCont) -> meta ! name aName ! content aCont) [
            ("title", textValue (NE.getNonEmpty title')),
            ("url", stringValue $ show pageUrl'),
            ("description", textValue (NE.getNonEmpty description')),
            ("robots", "index, follow"),
            ("theme-color", "#800080"),
            ("twitter:card", "summary_large_image"),
            -- ("twitter:site", "@..."),
            ("twitter:url", stringValue $ show pageUrl'),
            ("twitter:title", textValue (NE.getNonEmpty title')),
            ("twitter:description", textValue (NE.getNonEmpty description')),
            ("twitter:image", stringValue $ show previewImgUrl')
            ]
        meta ! name "viewport" ! content "width=device-width, initial-scale=1"
        traverse_ (\(aHE, aCont) -> meta ! httpEquiv aHE ! content aCont) [
            ("Content-Type", "text/html; charset=utf-8"),
            ("Who-is-awesome", "Raven"),
            ("X-UA-Compatible", "IE=edge,chrome=1")
            ]
        traverse_ (\(aProp, aCont) -> meta ! customAttribute "property" aProp ! content aCont) $ [
            ("og:title", textValue (NE.getNonEmpty title')),
            ("og:url", stringValue $ show pageUrl'),
            ("og:description", textValue (NE.getNonEmpty description')),
            ("og:locale", "en_GB"),
            ("og:image", stringValue $ show previewImgUrl')
            ] <> toOGList openGraphInfo'

htmlHead ∷ (MonadReader Website m) ⇒ m Html
htmlHead = do
    title' <- view Env.title
    metas' <- metas
    livereload' <- view livereload
    extraHead' <- extraHead
    pure . H.head $ do
        H.title $ toHtml (NE.getNonEmpty title')
        metas'
        commonHead
        extraHead'
        when livereload' . (script ! src "/js/livereload.js") $ mempty

css ∷ AttributeValue → Html
css sourceUrl = link ! rel "stylesheet" ! type_ "text/css" ! href sourceUrl ! customAttribute "crossorigin" "anonymous"

extCSS ∷ AttributeValue → AttributeValue → Html
extCSS sourceUrl integrityHash = link ! rel "stylesheet" ! type_ "text/css" ! href sourceUrl ! customAttribute "integrity" integrityHash ! customAttribute "crossorigin" "anonymous"

commonHead ∷ Html
commonHead = do
    meta ! charset "utf-8"
    meta ! name "viewport" ! content "width=device-width, initial-scale=1"
    meta ! name "theme-color" ! content "#800080"
    meta ! name "rating" ! content "General"
    meta ! name "referrer" ! content "no-referrer"
    link ! rel "license" ! href "LICENSE"
    link ! rel "shortcut icon" ! type_ "image/png" ! href "/img/favicon.png"
    link ! rel "author" ! type_ "text/plain" ! href "/humans.txt"
    extCSS "https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" "sha384-sRIl4kxILFvY47J16cr9ZwB07vP4J8+LH7qKQnuqkuIAvNWLzeN8tE5YBujZqJLB"
    css "https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css"
    -- css "https://fonts.googleapis.com/css?family=Caudex"
    css "https://fonts.googleapis.com/css?family=Lexend+Deca"
    css "/css/common-theme.css"
    css "/css/style.css"
