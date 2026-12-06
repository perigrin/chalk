sub blk(&) { $_[0]->() } print blk { "ran" }, "\n";
