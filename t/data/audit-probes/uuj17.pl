use v5.38; package Q { my %cfg = (a => 1); sub get { $cfg{$_[1]} } } say Q->get("a");
