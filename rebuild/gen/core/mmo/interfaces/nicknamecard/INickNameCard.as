// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.nicknamecard
{
   import flash.display.Sprite;
   import flash.text.TextField;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.material.nnamecard.NNameCard;
   
   public interface INickNameCard extends IInitService
   {
      
      function showYunYingPanel() : void;
      
      function showMainPanel() : void;
      
      function showBuyCardPanel() : void;
      
      function showDeleteCardPanel() : void;
      
      function showOpenLockPanel() : void;
      
      function showSetNamePanel(param1:UserNickNameCard) : void;
      
      function unUseCard() : void;
      
      function useCard(param1:int) : void;
      
      function getNickNameCardByUserId(param1:int, param2:int, param3:TextField = null, param4:Function = null) : Sprite;
      
      function getNickNameCardByUserName(param1:String, param2:int, param3:TextField = null, param4:Function = null) : Sprite;
      
      function getNickNameCardStrByUserId(param1:int, param2:Function) : void;
      
      function getNickNameCardStrByUserName(param1:String, param2:Function) : void;
      
      function getNickNameCardByStr(param1:int, param2:String, param3:String = null, param4:TextField = null, param5:Function = null) : Sprite;
      
      function getMyNickNameCard(param1:int, param2:TextField = null) : Sprite;
      
      function getMyCurrentNickNameCard() : UserNickNameCard;
      
      function getMyCardList() : Array;
      
      function getMyCardListWithCallback(param1:Function) : void;
      
      function getNickNameStrByStr(param1:String, param2:Boolean = true) : String;
      
      function getMyNickNameStr() : String;
      
      function getNickNameCardMaterialByGoodsId(param1:int) : NNameCard;
      
      function getGoodsIdByNickNameCardId(param1:int) : int;
      
      function canGetNewCard(param1:int = 1) : Boolean;
      
      function getNickNameCardCapacity() : int;
      
      function getNickNameMaxCardCapacity() : int;
   }
}

