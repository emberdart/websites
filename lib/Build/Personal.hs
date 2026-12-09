module Build.Personal where

import Build.Normal         qualified as Normal
import Control.Monad.Reader
import Data.Env.Types
import Site.Personal.Index

build ∷ (MonadReader Website m, MonadIO m) ⇒ m ()
build = Normal.build page page404
