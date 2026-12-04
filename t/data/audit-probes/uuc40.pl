use feature 'state'; sub c { state %h; $h{$_[0]}++; join ",", map {"$_$h{$_}"} sort keys %h } c("a"); print c("a"), "\n";
