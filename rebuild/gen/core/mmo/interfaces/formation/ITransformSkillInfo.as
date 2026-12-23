// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   public interface ITransformSkillInfo
   {
      
      function get transformer() : int;
      
      function get transformSkill() : int;
      
      function get effectLen() : int;
      
      function get effectIsFull() : Boolean;
      
      function petHasTransformEffect(param1:int) : Boolean;
      
      function petHasThisTransformEffect(param1:int, param2:int) : Boolean;
      
      function getTransformEffectPet(param1:int) : int;
      
      function getAllTransformEffectPet() : Array;
      
      function getTransformEffect(param1:int) : Array;
      
      function toString() : String;
      
      function getAllEffectIndexs() : Array;
      
      function amendmentTransformer(param1:FormationBase, param2:Array) : void;
   }
}

