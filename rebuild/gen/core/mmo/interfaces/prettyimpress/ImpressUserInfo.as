// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.prettyimpress
{
   public class ImpressUserInfo
   {
      
      private var _ownerUserName:String;
      
      private var _ownerNickName:String;
      
      public var vecImpressInfo:Vector.<PrettyImpressInfo> = new Vector.<PrettyImpressInfo>();
      
      public var receiveImpressCnt:int;
      
      public var sendImpressCnt:int;
      
      public function ImpressUserInfo(param1:String, param2:String)
      {
         super();
         this._ownerUserName = param1;
         this._ownerNickName = param2;
      }
      
      public function clone() : ImpressUserInfo
      {
         var _loc2_:PrettyImpressInfo = null;
         var _loc3_:PrettyImpressInfo = null;
         var _loc1_:ImpressUserInfo = new ImpressUserInfo(this._ownerUserName,this._ownerNickName);
         _loc1_.receiveImpressCnt = this.receiveImpressCnt;
         _loc1_.sendImpressCnt = this.sendImpressCnt;
         for each(_loc2_ in this.vecImpressInfo)
         {
            _loc3_ = _loc2_.clone();
            _loc1_.vecImpressInfo.push(_loc3_);
         }
         return _loc1_;
      }
      
      public function get ownerUserName() : String
      {
         return this._ownerUserName;
      }
      
      public function get ownerNickName() : String
      {
         return this._ownerNickName;
      }
      
      public function get arrImpressInfo() : Array
      {
         var arrInfo:Array = null;
         arrInfo = [];
         this.vecImpressInfo.forEach(function doHandle(param1:PrettyImpressInfo, param2:int, param3:Vector.<PrettyImpressInfo>):*
         {
            arrInfo.push(param1);
         });
         return arrInfo;
      }
      
      public function cloneVec() : Vector.<PrettyImpressInfo>
      {
         var _loc2_:PrettyImpressInfo = null;
         var _loc3_:PrettyImpressInfo = null;
         var _loc1_:Vector.<PrettyImpressInfo> = new Vector.<PrettyImpressInfo>();
         for each(_loc2_ in this.vecImpressInfo)
         {
            _loc3_ = _loc2_.clone();
            _loc1_.push(_loc3_);
         }
         return _loc1_;
      }
   }
}

