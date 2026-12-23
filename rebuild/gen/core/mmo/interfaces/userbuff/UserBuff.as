// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.userbuff
{
   public class UserBuff
   {
      
      public var buffId:int;
      
      public var name:String;
      
      public var description:String;
      
      public var onOrOff:Boolean;
      
      public var buffType:int;
      
      public var deadline:Number;
      
      public var leftSeconds:int;
      
      public var canClose:Boolean;
      
      public var isHide:Boolean;
      
      public function UserBuff(param1:int, param2:String, param3:String, param4:Boolean, param5:int, param6:Number, param7:int, param8:Boolean, param9:Boolean = false)
      {
         super();
         this.buffId = param1;
         this.name = param2;
         this.description = param3;
         this.onOrOff = param4;
         this.buffType = param5;
         this.deadline = param6;
         this.leftSeconds = param7;
         this.canClose = param8;
         this.isHide = param9;
      }
   }
}

