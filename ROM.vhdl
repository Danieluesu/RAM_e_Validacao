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
      0  => B"0001_011_000000000", -- LD R3,0
      1  => B"0001_100_000000000", -- LD R4,0
      2  => B"0001_001_000011110", -- LD R1,30
      3  => B"0010_100_011_100_000", -- ADD R4,R3,R4
      4  => B"0011_011_011_000001", -- ADDI R3,R3,1
      5  => B"0100_000_011_011110", -- SUBI R0,R3,30
      6  => B"1001_000000000011", -- BPL R0,R1,3
      7 => B"0110_101_100_000000", -- MOV R5,R4
      -- abaixo: casos omissos => (zero em todos os bits)
      others => (others=>'0')
   );
begin
      instruction <= content_rom(to_integer(address_ROM)) when read_en = '1' else
                     (others => '0');

end architecture;