
module Build.HamRadio where

import Build.Normal         qualified as Normal
import Control.Monad.Reader
import Data.Env.Types
import Site.HamRadio.Index

build ∷ (MonadReader Website m, MonadIO m) ⇒ m ()
build = Normal.build page page404
