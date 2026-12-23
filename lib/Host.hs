{-# LANGUAGE OverloadedStrings #-}

module Host where

import Control.Applicative
import Control.Concurrent
import Control.Lens
import Control.Monad.IO.Class
-- import Control.Monad.Random
import Data.Env.Types
import Data.NonEmpty qualified as NE
import Data.Text qualified as T
import Data.Text.IO qualified as TIO
import Network.URI.Lens
import Network.Wai.Application.Static
import Network.Wai.Handler.Warp
-- import Network.Wai.Middleware.RequestLogger
import System.Directory
import System.Environment

withHost :: (MonadIO m) => Website -> (Website -> m a) -> m a
withHost website action = do
    pwd <- liftIO getCurrentDirectory
    -- port <- liftIO $ getRandomR (1024 :: Int, 49152 :: Int)
    port <- liftIO $ (read <$> getEnv "PORT") <|> pure (9002 :: Int)
    liftIO . TIO.putStrLn $ "Serving application at " <> (T.pack pwd <> "/.sites/" <> website ^. slug . to NE.getNonEmpty) <> " on port " <> T.show port
    serverThreadId <- liftIO . forkIO . run port . staticApp . defaultFileServerSettings $ pwd <> "/.sites/" <> website ^. slug . to NE.getNonEmpty . to T.unpack
    liftIO . TIO.putStrLn $ "Application running on port " <> T.show port
    result <- action (
        website &
            (baseUrl . uriSchemeLens .~ "http:") .
            (baseUrl . uriAuthorityLens . mapped . uriRegNameLens .~ "localhost") .
            (baseUrl . uriAuthorityLens . mapped . uriPortLens .~ (":" <> show port))
        )
    liftIO . TIO.putStrLn $ "Killing application on port " <> T.show port
    liftIO . killThread $ serverThreadId
    liftIO . TIO.putStrLn $ "Killed application on port " <> T.show port
    pure result
