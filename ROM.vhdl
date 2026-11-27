library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ROM is
   port( 
       address_ROM : in  unsigned(6 downto 0);
       instruction : out unsigned(15 downto 0);
       read_en     : in  std_logic
   );
end entity;

architecture a_ROM of ROM is
   type mem is array (0 to 127) of unsigned(15 downto 0);
   constant content_rom : mem := (
      -- caso address_ROM => conteudo

      --0  => B"0001_000_000000010", -- LD R0,2
      --1  => B"0001_001_000000111", -- LD R1,7
      --2  => B"0001_010_000001101", -- LD R2,13
      --3  => B"0001_011_000010000", -- LD R3,16
      --4  => B"0001_100_000010100", -- LD R4,20
      --5  => B"1011_000_001_000010", -- SW R0, 2(R1) -- 2 para a posicao 9
      --6  => B"1011_100_100_000011", -- SW R4, 3(R4) -- 20 para a posicao 23
      --7  => B"1011_010_011_000110", -- SW R2, 6(R3) -- 13 para a posicao 22
      --8  => B"0010_101_011_100_000", -- ADD R5,R3,R4 -- R5 vai receber 36
      --9  => B"0010_110_000_010_000", -- ADD R6,R0,R2 -- R6 vai receber 15
      --10 => B"1010_101_001_000010", -- LW R5, 2(R1) -- R5 recebe 2
      --11 => B"1010_110_100_000011", -- LW R6, 3(R4) -- R6 recebe 20
      --12 => B"1010_111_011_000110", -- LW R7, 6(R3) -- R7 recebe 13


      0  => B"0001_000_000000010", -- LD R0,2
      1  => B"0001_001_000000010", -- LD R1,2
      2  => B"1011_000_001_000000", -- SW R0, 0(R1)
      3  => B"0011_000_000_000001", -- ADDI R0,R0,1
      4  => B"0011_001_001_000001", -- ADDI R1,R1,1
      5  => B"0100_010_001_101001", -- SUBI R2,R1,41
      6  => B"1001_000000000010", -- BPL R2,41,2
      -- 0 ao 6 preencheendo a RAM com valores 2 a 40

      7  => B"0001_000_000000000", -- LD R0,0

      8  => B"0001_001_000000010", -- LD R1,2
      9  => B"0001_010_000010100", -- LD R2, 20
      10 => B"0011_001_001_000010", -- ADDI R1,R1,2
      11 => B"1011_000_001_000000", -- SW R0, 0(R1)
      12 => B"1100_010_000000001", -- DEC R2 1
      13 => B"1001_000000001010", -- BPL R2,40,10
      -- eliminando os multiplos de 2 da RAM
      
      --13  => B"0001_001_000000110", -- LD R1,3
      --14  => B"0001_010_000001101   -- LD R2, 13
      --14 => B"0011_001_001_000011", -- ADDI R2,R1,3
      --15 => B"1011_000_001_000000", -- SW R0, 0(R1)
      --16 => B"0100_010_001_011110", -- SUBI R2,R1,30
      --17 => B"1001_000000001110", -- BPL R2,30,14
      -- eliminando os multiplos de 3 da RAM 
      
      --18  => B"0001_001_000001010", -- LD R1,5
      --19 => B"0011_001_001_000101", -- ADDI R1,R1,5
      --20 => B"1011_000_001_000000", -- SW R0, 0(R1)
      --21 => B"0100_010_001_011110", -- SUBI R2,R1,30
      --22 => B"1001_000000010011",   -- BPL R2,30,19
      -- eliminando os multiplos de 5 da RAM

      -- Nao precisamos fazer mais o 7, porque 5^2 é o maior valor que nao ultrapassa 32

      14  => B"0001_011_000000010", -- LD R3,2
      15 => B"1010_100_011_000000", -- LW R4, 0(R3)
      16 => B"0011_011_011_000001", -- ADDI R3,R3,1
      17 => B"0100_010_011_100001", -- SUBI R2,R3,33
      18 => B"1001_000000011000",   -- BPL R2,33,24

      others => (others=>'0')
   );
begin
      instruction <= content_rom(to_integer(address_ROM)) when read_en = '1' else
                     (others => '0');

end architecture;