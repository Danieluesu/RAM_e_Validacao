library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity BANCO_ULA_RAM is
    port( 
        clk : in  std_logic
    );
end entity;

architecture a_BANCO_ULA_RAM of BANCO_ULA_RAM is

    component ram is
        port( 
              clk      : in std_logic;
              endereco : in unsigned(6 downto 0);
              wr_en    : in std_logic;
              dado_in  : in unsigned(15 downto 0);
              dado_out : out unsigned(15 downto 0) 
        );
    end component;

    component BANCO_ULA is
        port( 
              clk_BU       : in  std_logic;
              rst_BU       : in  std_logic;
              wr_en_BU     : in  std_logic;
              cte          : in  signed(31 downto 0); -- constante a ser usada na ULA
              seletor_cte  : in  std_logic; -- seletor que define se a ULA vai receber uma constante
              seletor_1_BU : in  std_logic;
              seletor_2_BU : in  std_logic;
              Z_BU         : out std_logic;
              OV_BU        : out std_logic;
              N_BU         : out std_logic;
              r1_BU        : in  unsigned(2 downto 0);
              r2_BU        : in  unsigned(2 downto 0);
              wr_BU        : in  unsigned(2 downto 0);
              data_BU      : in  signed(31 downto 0);
              resultado_BU : out signed(31 downto 0)   
        );
    end component;

begin


end architecture;