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
      3  => B"1011_011_000000001", -- Posicao 1 da RAM recebe o valor do registrador R3
      4  => B"1011_001_000000100", -- Posicao 4 da RAM recebe o valor do registrador R1
      5  => B"0011_001_011_011110", -- ADDI R1,R3,30
      6  => B"0110_101_001_000000", -- MOV R5,R1 
      7  => B"1010_010_000000100", -- R2 recebe o valor da posicao 4 da RAM
      -- abaixo: casos omissos => (zero em todos os bits)
      others => (others=>'0')
   );
begin
      instruction <= content_rom(to_integer(address_ROM)) when read_en = '1' else
                     (others => '0');

end architecture;