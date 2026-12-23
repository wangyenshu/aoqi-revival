// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petfb
{
   public class FBPetDefine
   {
      
      private var _fightId:int;
      
      private var _displayId:int;
      
      private var _petDetailArr:Array;
      
      private var _speakContent:Array;
      
      public function FBPetDefine(param1:int, param2:int, param3:Array, param4:Array)
      {
         super();
         this._fightId = param1;
         this._displayId = param2;
         this._petDetailArr = param3;
         this._speakContent = param4;
      }
      
      public function get fightId() : int
      {
         return this._fightId;
      }
      
      public function get displayId() : int
      {
         return this._displayId;
      }
      
      public function get petDetailArr() : Array
      {
         return this._petDetailArr;
      }
      
      public function get speakContent() : Array
      {
         return this._speakContent;
      }
   }
}

