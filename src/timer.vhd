
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity timer is

generic (M : integer := 100000000);

  Port (
  
     clk, reset : in std_logic;
      timer_clr : in std_logic;
      timer_sel : in std_logic_vector (1 downto 0);
           done : out std_logic;
     open_phase : out std_logic_vector (1 downto 0)
     
   );

end timer;

architecture arch of timer is

signal            ms_reg, ms_next : unsigned (26 downto 0);
signal          sec_reg, sec_next : unsigned (3 downto 0);
signal                   sec_tick : std_logic; 
signal                     target : unsigned (3 downto 0);

begin

     process(clk,reset)
     
       begin
       
        if reset = '1' then
        
            ms_reg <= (others => '0');
           sec_reg <= (others => '0');
           
      elsif rising_edge(clk) then
      
           ms_reg <= ms_next;
          sec_reg <= sec_next;
            
        end if;
        
       end process;

--WE select timer
     
     process(timer_sel)
     
      begin 
       
          case timer_sel is
          
               when "00" =>
               
                          target <= to_unsigned(5,4);
                          
               when "01" =>   
     
                          target <= to_unsigned(4,4);
                          
               when "10" => 
               
                          target <= to_unsigned(11,4);
                          
               when "11" => 
               
                          target <= to_unsigned(4,4);
                         
               when others =>
               
                          target <= to_unsigned(0,4);         
                          
            end case;
            
          end process;
                          
--open phase decoder

        process (timer_sel, sec_reg)
        
          begin 
          
            open_phase <= "00";     --OPEN
            
          if timer_sel = "10" then  
          
            if sec_reg < 5 then     --door stays OPEN for 5 secs
            
               open_phase <= "00";

         elsif sec_reg < 8 then     --starts slow blinking for 3 secs
         
               open_phase <= "01";  --sub phase within OPEN when the LED starts slow blinking
              
         else 
            
               open_phase <= "10";  --fast blinks for 3 secs before closing
               
       end if;
       
      end if;
      
     end process;
     
--clock divider

     ms_next <= (others => '0') when (timer_clr = '1') else
     
                (others => '0') when (ms_reg = M-1) else
                    
                 ms_reg + 1;

    sec_tick <= '1' when ms_reg = M-1 and timer_clr = '0' else '0';

--seconds counter

    sec_next <= (others => '0') when timer_clr = '1' else
    
                 sec_reg + 1 when sec_tick = '1' and sec_reg < target else
                    
                 sec_reg;
                    
--done 

done <= '1' when sec_reg = target else '0';

end arch;

