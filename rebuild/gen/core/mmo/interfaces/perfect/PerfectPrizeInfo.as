// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.perfect
{
   public class PerfectPrizeInfo
   {
      
      private var _fullLevel:int;
      
      private var _fullGenius:int;
      
      private var _fullStargod:int;
      
      private var _fullStudy:int;
      
      private var _allPerfect:int;
      
      public function PerfectPrizeInfo(param1:int, param2:int, param3:int, param4:int, param5:int)
      {
         super();
         this._fullLevel = param1;
         this._fullGenius = param2;
         this._fullStargod = param3;
         this._fullStudy = param4;
         this._allPerfect = param5;
      }
      
      public function set fullLevel(param1:int) : void
      {
         this._fullLevel = param1;
      }
      
      public function get fullLevel() : int
      {
         return this._fullLevel;
      }
      
      public function set fullGenius(param1:int) : void
      {
         this._fullGenius = param1;
      }
      
      public function get fullGenius() : int
      {
         return this._fullGenius;
      }
      
      public function set fullStargod(param1:int) : void
      {
         this._fullStargod = param1;
      }
      
      public function get fullStargod() : int
      {
         return this._fullStargod;
      }
      
      public function set fullStudy(param1:int) : void
      {
         this._fullStudy = param1;
      }
      
      public function get fullStudy() : int
      {
         return this._fullStudy;
      }
      
      public function set allPerfect(param1:int) : void
      {
         this._allPerfect = param1;
      }
      
      public function get allPerfect() : int
      {
         return this._allPerfect;
      }
   }
}

