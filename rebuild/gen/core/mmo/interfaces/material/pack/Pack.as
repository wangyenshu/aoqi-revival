// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.pack
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialCommonData;
   import mmo.interfaces.material.MaterialTypes;
   
   public class Pack extends Material
   {
      
      private var _content:String;
      
      private var _bebroken:Boolean;
      
      private var _belongType:int;
      
      public function Pack(param1:int, param2:String, param3:String, param4:int, param5:String, param6:int = 100, param7:Boolean = false, param8:Boolean = false, param9:int = 0)
      {
         super(param1,MaterialTypes.TYPE_PACK,param2,param4,0,param7,param6,false,100,param5);
         this._content = param3;
         this._bebroken = param8;
         this._belongType = param9;
      }
      
      public function get content() : String
      {
         return this._content;
      }
      
      public function get contentArray() : Array
      {
         return MaterialCommonData.parseStrToArray(this._content);
      }
      
      public function get bebroken() : Boolean
      {
         return this._bebroken;
      }
      
      public function get belongType() : int
      {
         return this._belongType;
      }
   }
}

