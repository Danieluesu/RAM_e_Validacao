library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ROM is
   port( 
       address_ROM  : in  unsigned(6 downto 0);
       instruction  : out unsigned(15 downto 0);
       read_en      : in  std_logic
   );
end entity;

architecture a_ROM of ROM is
   type mem is array (0 to 127) of unsigned(15 downto 0);
   constant content_rom : mem := (
      -- caso address_ROM => conteudo
      0  => B"0001_011_000000001", -- LD R3,1
      1  => B"0001_100_000000100", -- LD R4,4
      2  => B"0001_001_000001001", -- LD R1,9
      3  => B"0001_010_000001010", -- LD R2,10
      4  => B"0001_101_000001111", -- LD R5,15
      5  => B"1011_011_100_000001", -- SW R3, 1(R4) -> carrega o valor do registrador R3 na posicao 1 + R4 da RAM
      6  => B"1011_001_101_000100", -- SW R1, 4(R5) -> carrega o valor do registrador R1 na posicao 4 + R5 da RAM
      7  => B"1011_010_010_000011", -- SW R2, 3(R2) -> carrega o valor do registrador R2 na posicao 3 + R2 da RAM
      8  => B"1010_000_100_000001", -- LW R3, 1(R4) -> carrega o valor da posicao 1 + R4 da RAM no registrador R0
      9  => B"1010_111_101_000100", -- LW R7, 4(R5) -> carrega o valor da posicao 4 + R5 da RAM no registrador R7
      -- abaixo: casos omissos => (zero em todos os bits)
      others => (others=>'0')
   );
begin
      instruction <= content_rom(to_integer(address_ROM)) when read_en = '1' else
                     (others => '0');

end architecture;