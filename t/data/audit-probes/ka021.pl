use feature 'state'; sub nx { state $n = 10; return $n++ } print nx(), nx(), nx(), "\n";
