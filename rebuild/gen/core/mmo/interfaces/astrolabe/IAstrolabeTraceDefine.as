// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.astrolabe
{
   import mmo.interfaces.astrolabe.enum.AstrolabeTraceLocatedType;
   
   public interface IAstrolabeTraceDefine
   {
      
      function get defineId() : int;
      
      function get iconId() : int;
      
      function get name() : String;
      
      function get isTBD() : Boolean;
      
      function findSign(param1:String) : Boolean;
      
      function get locatedType() : AstrolabeTraceLocatedType;
      
      function get isExclusive() : Boolean;
      
      function get lightUpCost() : String;
      
      function get lightUpCostMaterials() : Array;
      
      function get basicBuff() : String;
      
      function get twinkleBuff() : String;
      
      function get battlePower() : int;
      
      function get basicProps() : String;
      
      function get twinkleProps() : String;
      
      function decorateWithColor(param1:String) : String;
   }
}

