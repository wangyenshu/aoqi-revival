// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   public interface ITransformSkillDefine
   {
      
      function get id() : int;
      
      function get name() : String;
      
      function get desc() : String;
      
      function get effectCnt() : int;
      
      function effectToString(param1:int) : String;
      
      function get autoEffectDesc() : String;
      
      function get skillType() : TransformSkillType;
      
      function get hasAutoEffect() : Boolean;
      
      function getEffectFuncParam(param1:int) : String;
   }
}

