// Original JNI glue. The MPL engine and its sources are supplied separately.
#include <jni.h>
#include <codecvt>
#include <locale>
#include <memory>
#include <mutex>
#include <stdexcept>
#include <string>
#include "translator/service.h"
#include "translator/translation_model.h"
#include "common/logging.h"

namespace {
std::mutex gate;
std::unique_ptr<marian::bergamot::BlockingService> service;
std::shared_ptr<marian::bergamot::TranslationModel> model;
std::string utf8(JNIEnv* env, jstring value) {
  const jchar* data = env->GetStringChars(value, nullptr);
  std::u16string text(reinterpret_cast<const char16_t*>(data), env->GetStringLength(value));
  env->ReleaseStringChars(value, data);
  return std::wstring_convert<std::codecvt_utf8_utf16<char16_t>,char16_t>{}.to_bytes(text);
}
jstring javaString(JNIEnv* env, const std::string& value) {
  auto text = std::wstring_convert<std::codecvt_utf8_utf16<char16_t>,char16_t>{}.from_bytes(value);
  return env->NewString(reinterpret_cast<const jchar*>(text.data()), static_cast<jsize>(text.size()));
}
void error(JNIEnv* env, const std::exception& exception) {
  env->ThrowNew(env->FindClass("java/lang/IllegalStateException"), exception.what());
}
}
extern "C" JNIEXPORT void JNICALL
Java_com_traversation_traversation_1model_1lab_BergamotNative_load(JNIEnv* env,jobject,jstring config) {
  std::lock_guard<std::mutex> lock(gate);
  try {
    marian::setThrowExceptionOnAbort(true);
    model.reset(); service.reset();
    service=std::make_unique<marian::bergamot::BlockingService>(marian::bergamot::BlockingService::Config{});
    model=std::make_shared<marian::bergamot::TranslationModel>(
        marian::bergamot::parseOptionsFromString(utf8(env,config),false));
  } catch(const std::exception& failure) { model.reset();service.reset();error(env,failure); }
}
extern "C" JNIEXPORT jstring JNICALL
Java_com_traversation_traversation_1model_1lab_BergamotNative_translate(JNIEnv* env,jobject,jstring input) {
  std::lock_guard<std::mutex> lock(gate);
  try {
    if(!service||!model) throw std::runtime_error("Bergamot model not loaded");
    auto outputs=service->translateMultiple(model,{utf8(env,input)},{marian::bergamot::ResponseOptions{}});
    return javaString(env,outputs.at(0).target.text);
  } catch(const std::exception& failure) {error(env,failure);return nullptr;}
}
extern "C" JNIEXPORT void JNICALL
Java_com_traversation_traversation_1model_1lab_BergamotNative_unload(JNIEnv*,jobject) {
  std::lock_guard<std::mutex> lock(gate);model.reset();service.reset();
}
