// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petfb
{
   import flash.geom.Point;
   
   public class FBTreasureInfo
   {
      
      public var treasureName:String;
      
      public var cnName:String;
      
      public var isOnline:Boolean;
      
      public var sellboxPos:Point;
      
      public var openTimes:Array;
      
      public var petInfos:Array;
      
      public var locations:Array;
      
      public var fbNames:Array;
      
      public function FBTreasureInfo(param1:String, param2:String, param3:Boolean, param4:Point, param5:String, param6:Array, param7:Array, param8:Array)
      {
         var _loc11_:Array = null;
         var _loc12_:Array = null;
         var _loc13_:Array = null;
         var _loc14_:Date = null;
         var _loc15_:Date = null;
         super();
         this.treasureName = param1;
         this.cnName = param2;
         this.isOnline = param3;
         this.sellboxPos = param4;
         this.openTimes = new Array();
         var _loc9_:Array = param5.split("#");
         var _loc10_:int = 0;
         while(_loc10_ < _loc9_.length)
         {
            _loc11_ = String(_loc9_[_loc10_]).split("-");
            _loc12_ = String(_loc11_[0]).split(":");
            _loc13_ = String(_loc11_[1]).split(":");
            _loc14_ = new Date(null,null,null,_loc12_[0],_loc12_[1]);
            _loc15_ = new Date(null,null,null,_loc13_[0],_loc13_[1]);
            this.openTimes.push(_loc14_);
            this.openTimes.push(_loc15_);
            _loc10_++;
         }
         this.petInfos = param6;
         this.locations = param7;
         this.fbNames = param8;
      }
   }
}

