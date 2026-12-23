// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.money
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class Money extends Material
   {
      
      private var _desc:String;
      
      private var _dailyLimit:int;
      
      public function Money(param1:int, param2:String, param3:int, param4:int, param5:Boolean, param6:String)
      {
         super(param1,MaterialTypes.MONEY,param2,0,0,param5,param3,false,param4,param6);
         this._desc = param6;
      }
   }
}

