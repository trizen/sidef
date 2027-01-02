#!perl

use utf8;
use 5.018;
use strict;
use warnings;

use lib qw(lib);
use File::Spec;
use File::Temp qw(tempdir);
use Test::More;

plan tests => 4;

my $dir      = tempdir(CLEANUP => 1);
my $included = File::Spec->catfile($dir, 'included.sf');
my $script   = File::Spec->catfile($dir, 'script.sf');
my $compiled = File::Spec->catfile($dir, 'compiled.pl');

sub write_file {
    my ($file, $content) = @_;
    open my $fh, '>:utf8', $file or die "Can't write `$file`: $!";
    print {$fh} $content;
    close $fh;
}

write_file($included, <<'SIDEF');
func from_file(n) { n * 10 }
SIDEF

write_file($script, <<'SIDEF');
include "included.sf"
var x = 2
define K = 100;K;
say eval("x + K")
eval('x = 50')
say x
say eval('from_file(x)')
say eval('Gauss(1,2) * 3')
class Animal(name) { method hi { "I am #{self.name}" } }
say eval('class Dog << Animal {}; Dog("Rex").hi')
say (__FILE__ == __MAIN__)
say DATA.slurp.trim
__DATA__
ș
SIDEF

is(system($^X, '-Ilib', 'bin/sidef', '-c', '-o', $compiled, $script), 0, 'compiled with -c');

my $deparsed = `"$^X" -Ilib bin/sidef -Rperl "$script"`;
is($?, 0, 'deparsed with -Rperl');
utf8::decode($deparsed);

my $perl_file = File::Spec->catfile($dir, 'deparsed.pl');
write_file($perl_file, $deparsed);

# The generated programs don't need the included files
unlink($included);

foreach my $file ($compiled, $perl_file) {
    my $output = `"$^X" "$file"`;
    utf8::decode($output);
    is($output, "102\n50\n500\nGauss(3, 6)\nI am Rex\ntrue\nș\n", "eval in " . ($file eq $compiled ? '-c' : '-Rperl') . " output");
}
