import { WxpAppDataService, WxpLogUtils } from '@wxpusher/shared';
import { BridgeActionHandler, BridgeContext, BridgeEmitter, BridgeRequest } from '../WxpBridgeContracts';

/**
 * 对应 Android GetLoginInfoBridgeHandler。
 * 返回当前用户的登录信息。
 */
class GetLoginInfoBridgeHandlerImpl implements BridgeActionHandler {
  handle(request: BridgeRequest, _context: BridgeContext, emitter: BridgeEmitter): void {
    if (request.action === 'refreshLoginInfo') {
      WxpAppDataService.refreshLoginInfo().then(info => {
        if (info === null) {
          emitter.sendBridgeCallback(request.callbackId, false, undefined, '刷新登录资料失败，请重试');
        } else {
          emitter.sendBridgeCallback(request.callbackId, true);
        }
      }).catch(() => {
        emitter.sendBridgeCallback(request.callbackId, false, undefined, '刷新登录资料失败，请重试');
      });
    } else {
      this.sendLoginInfo(request, emitter);
    }
  }

  private sendLoginInfo(request: BridgeRequest, emitter: BridgeEmitter): void {
    const loginInfoStr = WxpAppDataService.getLoginInfoStr();
    let dataMap: Record<string, Object> = {};
    if (loginInfoStr && loginInfoStr.length > 0) {
      try {
        dataMap = JSON.parse(loginInfoStr) as Record<string, Object>;
      } catch (e) {
        WxpLogUtils.w('GetLoginInfoHandler', '解析登录信息失败');
      }
    }
    emitter.sendBridgeCallback(request.callbackId, true, dataMap);
  }
}

export const GetLoginInfoBridgeHandler: BridgeActionHandler = new GetLoginInfoBridgeHandlerImpl();
