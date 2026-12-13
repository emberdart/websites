{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE Unsafe            #-}
{-# OPTIONS_GHC -Wno-unsafe #-}

module Make where

import Control.Exception
import Control.Monad
import Control.Monad.Error.Class
import Control.Monad.Logger
import Control.Monad.Reader
import Control.Lens
import Data.ByteString.Lazy.Char8         qualified as BSL
import Data.Env.Types
import Data.Foldable
import Data.List                     (sortOn)
import Data.List.NonEmpty            (NonEmpty)
import Data.List.NonEmpty            qualified as LNE
import Data.NonEmpty                 qualified as NE
import Data.Ord                      (Down (Down))
import Data.Text                     qualified as T
import Data.Text.IO                  qualified as TIO
import Distribution.Simple.Utils
import Distribution.Verbosity
-- import GHC.Stack
import Site.Common.Blog.Post
import Site.Common.Blog.Types
import Site.Common.Redirect
import System.Directory              (createDirectoryIfMissing, doesFileExist, getDirectoryContents)
import System.FilePath               (dropFileName, (</>))
-- import System.PathZ
import Test.WebDriver
import Test.WebDriver.Capabilities
import Test.WebDriver.WD
import Text.Blaze.Html5              as H
import Text.Blaze.Html.Renderer.Utf8 (renderHtml)
import Network.URI

mkdirp :: MonadIO m => FilePath -> m ()
mkdirp dir = liftIO $ createDirectoryIfMissing True dir

-- wdToGenericMonad :: MonadIO m => Session -> WD result -> m result
-- wdToGenericMonad session action = liftIO . runStdoutLoggingT . runWD session $ action
-- 
-- saveScreenshotForOEmbed :: MonadIO m => Session -> URI -> FilePath -> m ()
-- saveScreenshotForOEmbed session uri toFile = do
--   ssExists <- liftIO . doesFileExist $ toFile
--   unless ssExists $ do
--     mkdirp (dropFileName toFile)
--     liftIO . putStrLn $ "Screenshotting " <> show uri <> " and saving to " <> toFile
--     wdToGenericMonad session $ do
--         openPage (show uri)
--         setWindowRect $ Rect 0 0 1200 630
--         saveScreenshot toFile

-- bah humbug
-- withWD :: forall (m :: Type -> Type) (result :: Type). (MonadUnliftIO m, MonadIO m) => (Session -> m result) -> m result
-- withWD action = liftIO . bracket mkEmptyWebDriverContext (runStdoutLoggingT . teardownWebDriverContext) $ \ctx -> do
--     session <- runStdoutLoggingT $ startSession ctx (DriverConfigGeckodriver {
--       driverConfigGeckodriver = "geckodriver",
--       driverConfigGeckodriverFlags = [],
--       driverConfigGeckodriverExtraEnv = Nothing,
--       driverConfigFirefox = "firefox",
--       driverConfigLogDir = Nothing
--     }) (defaultCaps {
--         _capabilitiesMozFirefoxOptions = Just $ defaultFirefoxOptions {
--             _firefoxOptionsArgs = Just [ "--headless" ]
--         }
--     }) "Firefox"
--     -- we can't 
--     res <- _ (action session :: m result) :: IO result
--     runStdoutLoggingT $ closeSession ctx session :: IO ()
--     (pure res :: IO result)

saveScreenshotForOEmbed :: MonadIO m => URI -> FilePath -> m ()
saveScreenshotForOEmbed uri toFile = do
  ssExists <- liftIO . doesFileExist $ toFile
  unless ssExists $ do
    mkdirp (dropFileName toFile)
    liftIO . putStrLn $ "Screenshotting " <> show uri <> " and saving to " <> toFile
    liftIO . bracket mkEmptyWebDriverContext (runFileLoggingT "/dev/null" . teardownWebDriverContext) $ \ctx -> runFileLoggingT "/dev/null" $ do
      session <- startSession ctx (DriverConfigGeckodriver {
        driverConfigGeckodriver = "geckodriver",
        driverConfigGeckodriverFlags = [],
        driverConfigGeckodriverExtraEnv = Nothing,
        driverConfigFirefox = "firefox",
        driverConfigLogDir = Nothing
      }) (defaultCaps {
          _capabilitiesMozFirefoxOptions = Just $ defaultFirefoxOptions {
              _firefoxOptionsArgs = Just [ "--headless" ]
          }
      }) "Firefox"
      runWD session $ do
        openPage (show uri)
        setWindowRect $ Rect 0 0 1200 630
        saveScreenshot toFile
      closeSession ctx session

prepare ∷ (MonadReader Website m, MonadIO m) => m ()
prepare = do
  ws <- ask
  let slug' = ws ^. slug
  let path' = T.unpack (NE.getNonEmpty slug')
  liftIO $ do
    putStrLn $ "Copying the common and static files..."
    installDirectoryContents (mkVerbosity defaultVerbosityHandles silent) "static/common" (".sites" </> path')
    installDirectoryContents (mkVerbosity defaultVerbosityHandles silent) ("static" </> path') (".sites" </> path')


make ∷ (MonadReader Website m, MonadIO m) => m Html → m Html → m ()
make page page404 = do
    ws <- ask
    let slug' = ws ^. slug
    let path' = T.unpack (NE.getNonEmpty slug')
    page' <- page
    page404' <- page404
    pageRedir <- pageRedirect "/"
    liftIO $ do
      for_ (ws ^. redirectSlugs) $ \redirectSlug -> do
        liftIO . putStrLn $ "Redirection creating in " <> ".sites" </> (T.unpack . NE.getNonEmpty $ redirectSlug)
        -- let redirectDirname = ".sites" </> (T.unpack . NE.gdtNonEmpty $ redirectSlug)
        installDirectoryContents (mkVerbosity defaultVerbosityHandles silent) ("static" </> (T.unpack . NE.getNonEmpty $ redirectSlug)) (".sites" </> (T.unpack . NE.getNonEmpty $ redirectSlug))
        BSL.writeFile (".sites" </> (T.unpack . NE.getNonEmpty $ redirectSlug) </> "index.html") $ renderHtml $ pageRedir
        BSL.writeFile (".sites" </> (T.unpack . NE.getNonEmpty $ redirectSlug) </> "404.html") $ renderHtml $ pageRedir
      BSL.writeFile (".sites" </> path' </> "index.html") $ renderHtml page'
      BSL.writeFile (".sites" </> path' </> "404.html") $ renderHtml page404'
      TIO.putStrLn $ NE.getNonEmpty slug' <> " compiled."
      -- saveScreenshotIfNotExistsForOEmbed (ws ^. pageUrl </> path') (".sites" </> path' </> "img" </> path' </> "embed.png")

foldtraverse ∷ (Monoid b', Traversable t, Applicative f) ⇒ (a' → f b') → t a' → f b'
foldtraverse f xs = fold <$> traverse f xs

buildMD ∷ forall m. (MonadReader Website m, MonadIO m) ⇒ FilePath → m (NonEmpty BlogPost, Html)
buildMD postsDir = do
  files' <- liftIO $ getDirectoryContents postsDir
  let fileNames = (postsDir </>) <$> files' -- if used in same line, use Compose
  validFiles <- liftIO $ filterM doesFileExist fileNames
  -- move this modify UP!
  posts <- liftIO (traverse (modifyError (userError . show) . makeBlogPost postsDir) validFiles)
  let sortedPosts = sortOn (Down . date . metadata) . filter (not . draft . metadata) $ posts
  case LNE.nonEmpty sortedPosts of
    -- TODO throw here instead
    Nothing -> liftIO $ fail "No valid, non-draft posts. Oh dear."
    Just sortedPosts' -> do
      -- potentially we could do this afterwards?
      renderedPosts <- foldtraverse renderPost sortedPosts'
      pure (sortedPosts', renderedPosts)
