# ABOUTME: every C function the C functor (Chalk::Native) names is one the runtime declares or defines, with
# ABOUTME: the type the functor reads it as: a call T2 makes of it links (lli resolves it from libc).
use 5.42.0;
use lib 'lib';
use Test::More;
use Chalk::Native;
use Chalk::Target::LLVM::Runtime;

my $rt = Chalk::Target::LLVM::Runtime::prelude();   # (the whole runtime: every declare it has)
my @names = Chalk::Native::names();
ok scalar(@names), 'the functor names a function';
for my $n (@names) {
    my $sig = Chalk::Native::signature("Chalk::Native::$n");
    my $args = join ', ', $sig->{args}->@*;
    my $params = join ', ', map {"\Q$_\E(?: %\\w+)?"} $sig->{args}->@*;   # (a definition names its parameters)
    like $rt, qr/^(?:declare|define internal) \Q$sig->{ll}\E \@\Q$sig->{c}\E\($params\)/m, "$n: the runtime has $sig->{ll} \@$sig->{c}($args)";
}
is Chalk::Native::signature('Chalk::Native::no_such'), undef, 'a name the functor does not declare is no Native function';

done_testing;
