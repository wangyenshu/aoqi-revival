// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.materialuse
{
   import mmo.interfaces.IInitService;
   import mmo.interfaces.battle.data.GainExpInfo;
   
   public interface IMaterialUseService extends IInitService
   {
      
      function getUseDefine(param1:int, param2:int) : MaterialUseDefine;
      
      function showGainExpPanel(param1:GainExpInfo, param2:Function) : void;
      
      function showLevelUpPanel(param1:GainExpInfo, param2:Function) : void;
      
      function showEvolutionPanel(param1:GainExpInfo, param2:Function) : void;
      
      function showGeniusChangePanel(param1:int, param2:Array, param3:int, param4:Function) : void;
      
      function showLearnChangePanel(param1:int, param2:int, param3:int, param4:Function) : void;
   }
}

