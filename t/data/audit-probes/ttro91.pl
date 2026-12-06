package K; our $VERSION = "1.5"; package main; print K->VERSION, eval { K->VERSION(2); 1 } ? "ok" : "old", "\n";
