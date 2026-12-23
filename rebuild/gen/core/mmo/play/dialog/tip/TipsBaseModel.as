// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.dialog.tip
{
   import mmo.loader.common.datastructures.HashMap;
   
   public class TipsBaseModel
   {
      
      public var cancelCallback:Function;
      
      public var needDiamond:int;
      
      public var needGold:int;
      
      public var okCallback:Function;
      
      public var oneKeyCallback:Function;
      
      public var type:int;
      
      public var attachTireTipObj:Object;
      
      private var artNumsHash:HashMap;
      
      private var frameHash:HashMap;
      
      private var textsHash:HashMap;
      
      private var userFunctionHash:HashMap;
      
      public function TipsBaseModel(param1:int = 1, param2:Function = null, param3:Function = null, param4:int = 0, param5:int = 0, param6:Function = null)
      {
         super();
         this.userFunctionHash = new HashMap();
         this.oneKeyCallback = null;
         this.okCallback = param2;
         this.cancelCallback = param3;
         this.needDiamond = param5;
         this.needGold = param4;
         this.type = param1;
         this.textsHash = new HashMap();
         this.artNumsHash = new HashMap();
         this.frameHash = new HashMap();
      }
      
      public function addArtNum(param1:String, param2:int) : TipsBaseModel
      {
         this.artNumsHash.add(param1,param2);
         return this;
      }
      
      public function addFrame(param1:String, param2:int) : void
      {
         this.frameHash.add(param1,param2);
      }
      
      public function addText(param1:String, param2:String) : void
      {
         this.textsHash.add(param1,param2);
      }
      
      public function addTextNum(param1:String, param2:int) : void
      {
         this.addText(param1,param2.toString());
      }
      
      public function addUserFunction(param1:String, param2:Function) : void
      {
         this.userFunctionHash.add(param1,param2);
      }
      
      public function getArtNumHash() : HashMap
      {
         return this.artNumsHash;
      }
      
      public function getFrameHash() : HashMap
      {
         return this.frameHash;
      }
      
      public function getTextsHash() : HashMap
      {
         return this.textsHash;
      }
      
      public function getUserFuncHash() : HashMap
      {
         return this.userFunctionHash;
      }
      
      public function showPanel(param1:String, param2:String) : void
      {
         new TipsWorkPanel(param1,param2,this).show();
      }
   }
}

