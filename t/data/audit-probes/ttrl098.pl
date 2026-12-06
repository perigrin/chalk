sub w { defined(caller(5)) ? "deep" : "shallow" } print w(), "\n";
