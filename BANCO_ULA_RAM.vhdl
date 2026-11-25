library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- se for carregar um valor para a RAM, o valor que vai ser carregado é o 
-- que está no registrador r2 do banco de registradores. Definido pelo opcode
-- da instrucao

entity BANCO_ULA_RAM is
    port( 
        clk           : in  std_logic;
        rst           : in  std_logic;
        wr_en_banco   : in  std_logic;
        wr_en_RAM     : in  std_logic;
        cte           : in  signed(31 downto 0); -- constante a ser usada na ULA
        seletor_banco : in  std_logic;
        seletor_cte   : in  std_logic; -- seletor que define se a ULA vai receber uma constante
        seletor_1     : in  std_logic;
        seletor_2     : in  std_logic;
        Z             : out std_logic;
        OV            : out std_logic;
        N             : out std_logic;
        r1            : in  unsigned(2 downto 0);
        r2            : in  unsigned(2 downto 0);
        wr            : in  unsigned(2 downto 0);
        seletor_RAM   : in  std_logic; -- seletor que define se a ULA vai enviar o resultado para a RAM
        numero_primo  : out signed(31 downto 0)
    );
end entity;

architecture a_BANCO_ULA_RAM of BANCO_ULA_RAM is

    component ram is
        port( 
            clk      : in std_logic;
            address  : in unsigned(6 downto 0);
            wr_en    : in std_logic;
            data_in  : in signed(31 downto 0);
            data_out : out signed(31 downto 0) 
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
            data_BU      : in  signed(31 downto 0); --entrada de dados para o banco de registradores 
            resultado_BU : out signed(31 downto 0);
            data_r2_RAM  : out signed(31 downto 0); -- saida de dados do banco de registradores para a RAM
            resultado_RAM : out unsigned(6 downto 0); -- saida de dados da ULA para a RAM
            seletor_RAM : in std_logic;
            numero_primo: out signed(31 downto 0)
        );
    end component;

    component MUX_RAM_ULA is
        port(
            seletor_banco : in  std_logic;
            data_RAM      : in  signed(31 downto 0);
            data_ULA      : in  signed(31 downto 0);
            data_out      : out signed(31 downto 0)
        );
    end component;

    signal aux_data_RAM, aux_data_ULA, aux_data_out, aux_data_r2_RAM : signed(31 downto 0);
    signal aux_resultado_RAM : unsigned(6 downto 0);

begin

    inst_MUX_RAM_ULA: MUX_RAM_ULA port map(
                                          seletor_banco => seletor_banco, 
                                          data_RAM      => aux_data_RAM, 
                                          data_ULA      => aux_data_ULA, 
                                          data_out      => aux_data_out
                                  );

    inst_RAM: ram port map(
                          clk      => clk, 
                          address  => aux_resultado_RAM, 
                          wr_en    => wr_en_RAM, 
                          data_in  => aux_data_r2_RAM, 
                          data_out => aux_data_RAM
                  );

    inst_BANCO_ULA: BANCO_ULA port map(
                                      clk_BU        => clk, 
                                      rst_BU        => rst, 
                                      wr_en_BU      => wr_en_banco,
                                      cte           => cte, 
                                      seletor_cte   => seletor_cte,
                                      seletor_1_BU  => seletor_1,
                                      seletor_2_BU  => seletor_2,
                                      Z_BU          => Z,
                                      OV_BU         => OV,
                                      N_BU          => N,
                                      r1_BU         => r1,
                                      r2_BU         => r2,
                                      wr_BU         => wr,
                                      data_BU       => aux_data_out,
                                      resultado_BU  => aux_data_ULA,
                                      data_r2_RAM   => aux_data_r2_RAM,
                                      seletor_RAM   => seletor_RAM,
                                      resultado_RAM => aux_resultado_RAM,
                                      numero_primo  => numero_primo
                              );

end architecture;